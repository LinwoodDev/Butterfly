import {
	base64ToBytes,
	buildEmbedUrl,
	bytesFromEmbedMessage,
	bytesToBase64,
	embedOrigin,
	sanitizeFileName,
	ViewState,
} from './butterfly';

// This script runs in the Joplin panel webview. It bridges two message
// channels:
// - `webviewApi` to/from the plugin main script (src/index.ts), which owns
//   Joplin notes and resources, and
// - `postMessage` to/from the Butterfly embed iframe, following
//   https://docs.butterfly.linwood.dev/embed (only messages whose origin
//   matches the configured embed URL and whose source is the iframe are
//   accepted).

declare const webviewApi: {
	postMessage: (message: object) => Promise<unknown>;
	onMessage: (callback: (message: PanelStateMessage | { type: string; message?: string }) => void) => void;
};

interface PanelStateMessage {
	type: 'state';
	noteId: string | null;
	title: string;
	embedUrl: string;
	dataBase64: string | null;
	viewState: ViewState | null;
	hasDrawing: boolean;
}

interface PendingRequest {
	resolve: (message: unknown) => void;
	reject: (error: Error) => void;
	timer: ReturnType<typeof setTimeout>;
}

// Methods whose `message` reply uses the same type as the request.
const RESPONSE_TYPES = new Set(['getData', 'getViewState', 'getThumbnail', 'render', 'renderSVG']);

const frame = document.getElementById('butterfly-frame') as HTMLIFrameElement | null;
const statusEl = document.getElementById('butterfly-status');
const saveButton = document.getElementById('butterfly-save') as HTMLButtonElement | null;
const newButton = document.getElementById('butterfly-new') as HTMLButtonElement | null;
const pngButton = document.getElementById('butterfly-png') as HTMLButtonElement | null;

let targetOrigin: string | null = null;
let currentState: PanelStateMessage | null = null;
let appliedState: PanelStateMessage | null = null;
let loadedNoteId: string | null = null;
let loadedEmbedUrl: string | null = null;
let iframeReady = false;
let dirty = false;
let latestBytes: Uint8Array | null = null;
let latestViewState: ViewState | null = null;
let queue: Promise<void> = Promise.resolve();

const pending = new Map<string, PendingRequest>();

function setStatus(text: string): void {
	if (statusEl) statusEl.textContent = text;
}

function enqueue(task: () => Promise<void>): void {
	queue = queue.then(task).catch((error) => {
		setStatus(`Error: ${error instanceof Error ? error.message : String(error)}`);
	});
}

function sendToButterfly(type: string, message?: unknown): void {
	if (!frame?.contentWindow || !targetOrigin) return;
	frame.contentWindow.postMessage({ type, message }, targetOrigin);
}

function requestFromButterfly(type: string, message?: unknown, timeoutMs = 15000): Promise<unknown> {
	return new Promise((resolve, reject) => {
		const existing = pending.get(type);
		if (existing) {
			clearTimeout(existing.timer);
			existing.reject(new Error(`Another ${type} request is already pending`));
		}
		const timer = setTimeout(() => {
			pending.delete(type);
			reject(new Error(`Butterfly did not reply to ${type}`));
		}, timeoutMs);
		pending.set(type, { resolve, reject, timer });
		sendToButterfly(type, message);
	});
}

function settlePending(type: string, message: unknown): boolean {
	const request = pending.get(type);
	if (!request) return false;
	pending.delete(type);
	clearTimeout(request.timer);
	request.resolve(message);
	return true;
}

interface CollectedDrawing {
	dataBase64: string | null;
	pngBase64: string | null;
	viewState: ViewState | null;
}

async function collectDrawing(): Promise<CollectedDrawing> {
	const dataMessage = await requestFromButterfly('getData');
	const bytes = bytesFromEmbedMessage(dataMessage) ?? latestBytes;

	let viewState = latestViewState;
	try {
		const viewMessage = await requestFromButterfly('getViewState');
		if (viewMessage && typeof viewMessage === 'object') viewState = viewMessage as ViewState;
	} catch {
		// Keep the last viewChange value (or null).
	}

	let pngBase64: string | null = null;
	try {
		const rendered = await requestFromButterfly('render', { renderBackground: true });
		if (typeof rendered === 'string' && rendered) pngBase64 = rendered;
	} catch {
		// Fall through to the captured thumbnail.
	}
	if (!pngBase64) {
		try {
			const thumbnail = await requestFromButterfly('getThumbnail', 'png');
			if (typeof thumbnail === 'string' && thumbnail) pngBase64 = thumbnail;
		} catch {
			// The .bfly file is still saved; only the preview is missing.
		}
	}

	return {
		dataBase64: bytes ? bytesToBase64(bytes) : null,
		pngBase64,
		viewState,
	};
}

async function saveCurrentDrawing(): Promise<void> {
	if (!loadedNoteId) throw new Error('No note is loaded in the Butterfly panel');
	setStatus('Saving drawing to the note…');
	const collected = await collectDrawing();
	if (!collected.dataBase64) throw new Error('Butterfly returned no document data');
	await webviewApi.postMessage({
		type: 'saveDrawing',
		noteId: loadedNoteId,
		dataBase64: collected.dataBase64,
		pngBase64: collected.pngBase64,
		viewState: collected.viewState,
	});
	dirty = false;
	setStatus('Drawing saved to the note');
}

async function applyCurrentState(): Promise<void> {
	if (!currentState || !frame) return;
	if (!currentState.noteId) {
		loadedNoteId = null;
		loadedEmbedUrl = null;
		frame.removeAttribute('src');
		setStatus('Open a note to edit its Butterfly drawing');
		return;
	}

	const embedUrl = buildEmbedUrl(currentState.embedUrl, sanitizeFileName(currentState.title));
	targetOrigin = embedOrigin(currentState.embedUrl);
	if (loadedNoteId === currentState.noteId && frame.src === embedUrl) {
		// The same document is already loaded (e.g. the editor command ran
		// again). Re-sending setData would discard unsaved changes.
		setStatus(currentState.hasDrawing ? `Editing the drawing in “${currentState.title}”` : `New drawing for “${currentState.title}”`);
		return;
	}
	loadedNoteId = currentState.noteId;
	loadedEmbedUrl = embedUrl;
	dirty = false;
	latestBytes = null;
	latestViewState = currentState.viewState;
	iframeReady = false;
	setStatus(currentState.hasDrawing ? `Editing the drawing in “${currentState.title}”` : `New drawing for “${currentState.title}”`);
	if (frame.src !== embedUrl) frame.src = embedUrl;
	await applyDataWhenReady();
}

async function applyDataWhenReady(): Promise<void> {
	// The iframe `load` handler calls this again once the embed is ready;
	// if it already is, apply the pending document now.
	if (!iframeReady || !currentState || appliedState === currentState) return;
	appliedState = currentState;
	if (currentState.dataBase64) {
		const bytes = Array.from(base64ToBytes(currentState.dataBase64));
		sendToButterfly('setData', currentState.viewState
			? { data: bytes, viewState: currentState.viewState }
			: bytes);
	}
}

function handleState(state: PanelStateMessage): void {
	if (loadedNoteId && state.noteId !== loadedNoteId && dirty) {
		enqueue(async () => {
			// Save the drawing of the note the user is leaving before the
			// iframe is pointed at the newly selected note.
			try {
				await saveCurrentDrawing();
			} catch (error) {
				setStatus(`Could not save the previous drawing: ${error instanceof Error ? error.message : String(error)}`);
			}
			currentState = state;
			await applyCurrentState();
		});
		return;
	}
	currentState = state;
	enqueue(applyCurrentState);
}

async function init(): Promise<void> {
	if (!frame) return;

	frame.addEventListener('load', () => {
		if (!loadedEmbedUrl || frame.src !== loadedEmbedUrl) return;
		iframeReady = true;
		// Per the embed documentation, request the view state first so
		// Butterfly pins this window as the allowed parent origin. Waiting
		// for its reply also guarantees its message listener is ready
		// before setData is sent.
		void requestFromButterfly('getViewState')
			.then(() => applyDataWhenReady())
			.catch(() => applyDataWhenReady());
	});

	window.addEventListener('message', (event) => {
		if (event.source !== frame.contentWindow) return;
		if (targetOrigin && event.origin !== targetOrigin) return;

		const { type, message } = (event.data ?? {}) as { type?: string; message?: unknown };
		if (!type) return;

		if (RESPONSE_TYPES.has(type) && settlePending(type, message)) {
			if (type === 'getViewState' && message && typeof message === 'object') {
				latestViewState = message as ViewState;
			}
			return;
		}

		if (type === 'save' || type === 'exit') {
			const bytes = bytesFromEmbedMessage(message);
			if (bytes) latestBytes = bytes;
			dirty = true;
			enqueue(saveCurrentDrawing);
		} else if (type === 'change') {
			const bytes = bytesFromEmbedMessage(message);
			if (bytes) latestBytes = bytes;
			dirty = true;
			setStatus('Unsaved changes — press “Save to note”');
		} else if (type === 'viewChange') {
			if (message && typeof message === 'object') latestViewState = message as ViewState;
		} else if (type === 'error') {
			setStatus(`Butterfly error: ${typeof message === 'string' ? message : JSON.stringify(message)}`);
		}
	});

	saveButton?.addEventListener('click', () => enqueue(saveCurrentDrawing));
	newButton?.addEventListener('click', () => {
		sendToButterfly('reset');
		dirty = true;
		setStatus('Blank canvas — press “Save to note” to store it in the note');
	});
	pngButton?.addEventListener('click', () => {
		enqueue(async () => {
			const rendered = await requestFromButterfly('render', { renderBackground: true });
			if (typeof rendered !== 'string' || !rendered) throw new Error('Butterfly returned no PNG data');
			const bytes = base64ToBytes(rendered);
			const url = URL.createObjectURL(new Blob([bytes], { type: 'image/png' }));
			const link = document.createElement('a');
			link.href = url;
			link.download = sanitizeFileName(currentState?.title).replace(/\.bfly$/, '.png');
			link.click();
			setTimeout(() => URL.revokeObjectURL(url), 1000);
		});
	});

	webviewApi.onMessage((message) => {
		if (message.type === 'state') {
			handleState(message as PanelStateMessage);
		} else if (message.type === 'error') {
			setStatus(`Error: ${message.message ?? 'unknown error'}`);
		}
	});

	try {
		const initial = await webviewApi.postMessage({ type: 'panelReady' });
		if (initial && typeof initial === 'object') handleState(initial as PanelStateMessage);
	} catch (error) {
		setStatus(`Error: ${error instanceof Error ? error.message : String(error)}`);
	}
}

void init();

export default {};
