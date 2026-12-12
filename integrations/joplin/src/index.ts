import joplin from 'api';
import { MenuItemLocation, ModelType, SettingItemType, ToastType, ToolbarButtonLocation } from 'api/types';
import * as fs from 'fs';
import * as os from 'os';
import * as path from 'path';
import {
	DEFAULT_EMBED_URL,
	DRAWING_USER_DATA_KEY,
	DrawingData,
	parseDrawingData,
	upsertDrawingSection,
	ViewState,
} from './butterfly';

const PANEL_ID = 'butterflyPanel';
const COMMAND_OPEN_EDITOR = 'butterfly.openEditor';

interface PanelState {
	type: 'state';
	noteId: string | null;
	title: string;
	embedUrl: string;
	dataBase64: string | null;
	viewState: ViewState | null;
	hasDrawing: boolean;
}

interface SaveDrawingMessage {
	type: 'saveDrawing';
	noteId: string;
	dataBase64: string;
	pngBase64?: string | null;
	viewState?: ViewState | null;
}

let panelHandle: string | null = null;
let currentNoteId: string | null = null;

async function showToast(message: string, type: ToastType = ToastType.Info): Promise<void> {
	try {
		await joplin.views.dialogs.showToast({ message, type });
	} catch {
		// Toasts are unavailable on some platforms; the panel status shows it.
	}
}

async function getDrawing(noteId: string): Promise<DrawingData | null> {
	try {
		const raw = await joplin.data.userDataGet(ModelType.Note, noteId, DRAWING_USER_DATA_KEY);
		return parseDrawingData(raw);
	} catch {
		return null;
	}
}

async function setDrawing(noteId: string, drawing: DrawingData): Promise<void> {
	await joplin.data.userDataSet(ModelType.Note, noteId, DRAWING_USER_DATA_KEY, drawing);
}

/**
 * Creates (or updates) a Joplin resource from in-memory bytes.
 *
 * The data API only creates resources from files, so the bytes are written
 * to a temporary file first and registered with `joplin.data.post` (or
 * `put` to keep the same resource ID when updating).
 */
async function putResource(
	bytes: Buffer,
	fileName: string,
	title: string,
	existingResourceId?: string | null,
): Promise<string> {
	const tempPath = path.join(os.tmpdir(), `butterfly-${Date.now()}-${Math.random().toString(36).slice(2)}-${fileName}`);
	await fs.promises.writeFile(tempPath, bytes);
	try {
		const resource = existingResourceId
			? await joplin.data.put(['resources', existingResourceId], null, { title }, [{ path: tempPath }])
			: await joplin.data.post(['resources'], null, { title }, [{ path: tempPath }]);
		if (!resource?.id) throw new Error(`Joplin did not return a resource id for ${fileName}`);
		return resource.id;
	} finally {
		await fs.promises.unlink(tempPath).catch(() => undefined);
	}
}

async function readResourceBase64(resourceId: string): Promise<string | null> {
	try {
		const resourcePath = await joplin.data.resourcePath(resourceId);
		const bytes = await fs.promises.readFile(resourcePath);
		return bytes.toString('base64');
	} catch {
		return null;
	}
}

async function embedUrlSetting(): Promise<string> {
	const value = await joplin.settings.value('embedUrl');
	return typeof value === 'string' && value.trim() ? value : DEFAULT_EMBED_URL;
}

async function loadPanelState(noteId: string | null): Promise<PanelState> {
	const embedUrl = await embedUrlSetting();
	if (!noteId) {
		return { type: 'state', noteId: null, title: '', embedUrl, dataBase64: null, viewState: null, hasDrawing: false };
	}

	const note = await joplin.data.get(['notes', noteId], { fields: ['id', 'title'] }).catch(() => null);
	const drawing = await getDrawing(noteId);
	const dataBase64 = drawing?.bflyResourceId ? await readResourceBase64(drawing.bflyResourceId) : null;

	return {
		type: 'state',
		noteId,
		title: note?.title ?? '',
		embedUrl,
		dataBase64,
		viewState: drawing?.viewState ?? null,
		hasDrawing: Boolean(drawing?.bflyResourceId && dataBase64),
	};
}

async function pushPanelState(): Promise<void> {
	if (!panelHandle) return;
	try {
		const state = await loadPanelState(currentNoteId);
		joplin.views.panels.postMessage(panelHandle, state);
	} catch (error) {
		joplin.views.panels.postMessage(panelHandle, {
			type: 'error',
			message: error instanceof Error ? error.message : String(error),
		});
	}
}

async function saveDrawing(message: SaveDrawingMessage): Promise<{ ok: true; bflyResourceId: string; pngResourceId: string | null }> {
	if (!message.noteId) throw new Error('No note is selected for the Butterfly drawing');
	if (!message.dataBase64) throw new Error('Butterfly returned no document data');

	const previous = await getDrawing(message.noteId);

	const bflyResourceId = await putResource(
		Buffer.from(message.dataBase64, 'base64'),
		'drawing.bfly',
		'Butterfly drawing.bfly',
		previous?.bflyResourceId,
	);

	let pngResourceId: string | null = previous?.pngResourceId ?? null;
	if (message.pngBase64) {
		pngResourceId = await putResource(
			Buffer.from(message.pngBase64, 'base64'),
			'drawing.png',
			'Butterfly drawing.png',
			previous?.pngResourceId,
		);
	}

	const drawing: DrawingData = {
		bflyResourceId,
		pngResourceId,
		viewState: message.viewState ?? null,
	};
	await setDrawing(message.noteId, drawing);

	const note = await joplin.data.get(['notes', message.noteId], { fields: ['id', 'body'] });
	const newBody = upsertDrawingSection(note?.body ?? '', { bflyResourceId, pngResourceId }, previous);
	if (newBody !== note.body) {
		await joplin.data.put(['notes', message.noteId], null, { body: newBody });
	}

	return { ok: true, bflyResourceId, pngResourceId };
}

async function openEditorForCurrentNote(): Promise<void> {
	const note = await joplin.workspace.selectedNote();
	if (!note?.id) {
		await showToast('Open a note first, then open the Butterfly editor', ToastType.Error);
		return;
	}
	currentNoteId = note.id;
	if (!panelHandle) return;
	await joplin.views.panels.show(panelHandle, true);
	await pushPanelState();
}

const panelHtml = `
<style>
	body { margin: 0; font-family: sans-serif; }
	.butterfly-panel { display: flex; flex-direction: column; height: 100vh; box-sizing: border-box; }
	.butterfly-toolbar { display: flex; flex-wrap: wrap; gap: 0.5rem; align-items: center; padding: 0.5rem; }
	.butterfly-toolbar button { cursor: pointer; padding: 0.35rem 0.7rem; }
	#butterfly-status { flex: 1 1 12rem; overflow-wrap: anywhere; }
	#butterfly-frame { flex: 1; width: 100%; border: 0; }
</style>
<div class="butterfly-panel">
	<div class="butterfly-toolbar">
		<button id="butterfly-save" type="button">Save to note</button>
		<button id="butterfly-new" type="button">New blank</button>
		<button id="butterfly-png" type="button">Export PNG</button>
		<span id="butterfly-status" role="status">Open a note, then open the Butterfly editor</span>
	</div>
	<iframe id="butterfly-frame" title="Butterfly editor" allowtransparency="true"></iframe>
</div>
`;

joplin.plugins.register({
	onStart: async function () {
		await joplin.settings.registerSection('butterfly', {
			label: 'Butterfly',
			iconName: 'fas fa-pen-nib',
			description: 'Draw on an endless canvas inside Joplin using the Butterfly embed.',
		});
		await joplin.settings.registerSettings({
			embedUrl: {
				value: DEFAULT_EMBED_URL,
				type: SettingItemType.String,
				section: 'butterfly',
				public: true,
				label: 'Butterfly embed URL',
				description: 'URL of the Butterfly embed app. Point this at a self-hosted Butterfly web app if you do not want to use the hosted one.',
			},
		});

		panelHandle = await joplin.views.panels.create(PANEL_ID);
		await joplin.views.panels.setHtml(panelHandle, panelHtml);
		await joplin.views.panels.addScript(panelHandle, './panel.js');
		await joplin.views.panels.onMessage(panelHandle, async (message: unknown) => {
			const type = (message as { type?: unknown } | null)?.type;
			if (type === 'panelReady') {
				return loadPanelState(currentNoteId);
			}
			if (type === 'saveDrawing') {
				return saveDrawing(message as SaveDrawingMessage);
			}
			return null;
		});

		await joplin.commands.register({
			name: COMMAND_OPEN_EDITOR,
			label: 'Open Butterfly editor',
			iconName: 'fas fa-pen-nib',
			execute: async () => {
				await openEditorForCurrentNote();
			},
		});
		await joplin.views.toolbarButtons.create('butterflyOpenEditor', COMMAND_OPEN_EDITOR, ToolbarButtonLocation.EditorToolbar);
		await joplin.views.menuItems.create('butterflyOpenEditorMenuItem', COMMAND_OPEN_EDITOR, MenuItemLocation.Note);

		await joplin.workspace.onNoteSelectionChange(async (event: { value: string[] }) => {
			currentNoteId = event.value?.[0] ?? null;
			if (panelHandle && await joplin.views.panels.visible(panelHandle)) {
				await pushPanelState();
			}
		});
	},
});
