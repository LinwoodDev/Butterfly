// Pure helpers shared by the plugin main script (src/index.ts), the panel
// webview script (src/panel.ts) and the unit tests (test/butterfly.test.ts).
//
// This module must not import the Joplin `api` module so that it can run
// unchanged in Node (tests, plugin process) and in the panel webview.

export const DEFAULT_EMBED_URL = 'https://web.butterfly.linwood.dev/embed';

export const DRAWING_HEADING = '## Butterfly drawing';
export const DRAWING_USER_DATA_KEY = 'butterfly.drawing';

export interface ViewState {
	x: number;
	y: number;
	zoom: number;
	rotation: number;
}

export interface DrawingData {
	bflyResourceId?: string | null;
	pngResourceId?: string | null;
	viewState?: ViewState | null;
}

export function isViewState(value: unknown): value is ViewState {
	if (!value || typeof value !== 'object') return false;
	const v = value as Record<string, unknown>;
	return (
		typeof v.x === 'number' && Number.isFinite(v.x) &&
		typeof v.y === 'number' && Number.isFinite(v.y) &&
		typeof v.zoom === 'number' && Number.isFinite(v.zoom) &&
		typeof v.rotation === 'number' && Number.isFinite(v.rotation)
	);
}

/** Validates a value read back from Joplin note user data. */
export function parseDrawingData(value: unknown): DrawingData | null {
	if (!value || typeof value !== 'object') return null;
	const v = value as Record<string, unknown>;
	const bflyResourceId = typeof v.bflyResourceId === 'string' && v.bflyResourceId ? v.bflyResourceId : null;
	const pngResourceId = typeof v.pngResourceId === 'string' && v.pngResourceId ? v.pngResourceId : null;
	if (!bflyResourceId && !pngResourceId) return null;
	return {
		bflyResourceId,
		pngResourceId,
		viewState: isViewState(v.viewState) ? v.viewState : null,
	};
}

/**
 * Builds the embed iframe URL from the configured embed URL.
 *
 * Any query parameters already present in the configured URL are kept;
 * missing embed options get the plugin defaults (see the Butterfly embed
 * documentation). The `fileName` parameter is display-only in Butterfly.
 */
export function buildEmbedUrl(embedUrl: string, fileName?: string | null): string {
	let url: URL;
	try {
		url = new URL(embedUrl);
	} catch {
		throw new Error(`Invalid Butterfly embed URL: ${embedUrl}`);
	}
	if (!url.searchParams.has('save')) url.searchParams.set('save', 'true');
	if (!url.searchParams.has('editable')) url.searchParams.set('editable', 'true');
	if (!url.searchParams.has('fullScreen')) url.searchParams.set('fullScreen', 'layoutOnly');
	if (!url.searchParams.has('language')) url.searchParams.set('language', 'user');
	if (fileName) url.searchParams.set('fileName', fileName);
	return url.toString();
}

/** Origin the panel should accept Butterfly postMessage events from. */
export function embedOrigin(embedUrl: string): string | null {
	try {
		return new URL(embedUrl).origin;
	} catch {
		return null;
	}
}

/** Turns a note title into a display file name for the embed (`*.bfly`). */
export function sanitizeFileName(title: string | null | undefined): string {
	let name = (title ?? '')
		.replace(/[/\\:*?"<>|]/g, ' ')
		.replace(/[\u0000-\u001f\u007f]/g, ' ')
		.replace(/\s+/g, ' ')
		.trim()
		.replace(/\.bfly$/i, '')
		.trim();
	if (!name) name = 'Untitled drawing';
	return `${name}.bfly`;
}

const base64Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

/** Encodes bytes as Base64. Works in both Node and the panel webview. */
export function bytesToBase64(bytes: Uint8Array): string {
	if (typeof btoa === 'function') {
		let binary = '';
		const chunkSize = 0x8000;
		for (let i = 0; i < bytes.byteLength; i += chunkSize) {
			binary += String.fromCharCode(...bytes.subarray(i, i + chunkSize));
		}
		return btoa(binary);
	}
	let out = '';
	for (let i = 0; i < bytes.byteLength; i += 3) {
		const a = bytes[i];
		const b = i + 1 < bytes.byteLength ? bytes[i + 1] : 0;
		const c = i + 2 < bytes.byteLength ? bytes[i + 2] : 0;
		out += base64Alphabet[a >> 2];
		out += base64Alphabet[((a & 0x03) << 4) | (b >> 4)];
		out += i + 1 < bytes.byteLength ? base64Alphabet[((b & 0x0f) << 2) | (c >> 6)] : '=';
		out += i + 2 < bytes.byteLength ? base64Alphabet[c & 0x3f] : '=';
	}
	return out;
}

/** Decodes Base64 to bytes. Works in both Node and the panel webview. */
export function base64ToBytes(base64: string): Uint8Array {
	if (typeof atob === 'function') {
		const binary = atob(base64);
		const bytes = new Uint8Array(binary.length);
		for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
		return bytes;
	}
	const clean = base64.replace(/[^A-Za-z0-9+/=]/g, '');
	const bytes: number[] = [];
	for (let i = 0; i < clean.length; i += 4) {
		const a = base64Alphabet.indexOf(clean[i]);
		const b = base64Alphabet.indexOf(clean[i + 1]);
		const c = clean[i + 2] === '=' ? -1 : base64Alphabet.indexOf(clean[i + 2]);
		const d = clean[i + 3] === '=' ? -1 : base64Alphabet.indexOf(clean[i + 3]);
		bytes.push(((a << 2) | (b >> 4)) & 0xff);
		if (c >= 0) bytes.push((((b & 0x0f) << 4) | (c >> 2)) & 0xff);
		if (d >= 0) bytes.push((((c & 0x03) << 6) | d) & 0xff);
	}
	return Uint8Array.from(bytes);
}

/**
 * Extracts document bytes from a Butterfly embed message payload.
 *
 * The embed documentation sends `List<int>` values, but depending on the
 * transport the payload can also arrive as a typed array, an ArrayBuffer or
 * a plain object with numeric keys (the same shapes the embed example page
 * in the Butterfly documentation handles).
 */
export function bytesFromEmbedMessage(message: unknown): Uint8Array | undefined {
	if (message == null) return undefined;
	if (message instanceof Uint8Array) return message;
	if (message instanceof ArrayBuffer) return new Uint8Array(message);
	if (ArrayBuffer.isView(message)) {
		return new Uint8Array(message.buffer, message.byteOffset, message.byteLength);
	}
	if (Array.isArray(message)) return Uint8Array.from(message);
	if (typeof message === 'object') {
		const record = message as Record<string, unknown>;
		if (typeof record.length === 'number') return Uint8Array.from(message as ArrayLike<number>);
		const keys = Object.keys(record);
		if (
			keys.length > 0 &&
			keys.every((key) => /^\d+$/.test(key)) &&
			keys.every((key) => Number.isInteger(record[key]))
		) {
			return Uint8Array.from(keys.sort((a, b) => Number(a) - Number(b)).map((key) => record[key] as number));
		}
	}
	return undefined;
}

export function resourceRef(resourceId: string): string {
	return `:/${resourceId}`;
}

function drawingSectionLines(drawing: { bflyResourceId: string; pngResourceId?: string | null }): string[] {
	const lines: string[] = [];
	if (drawing.pngResourceId) lines.push(`![Butterfly drawing](${resourceRef(drawing.pngResourceId)})`);
	lines.push(`[Butterfly drawing (.bfly)](${resourceRef(drawing.bflyResourceId)})`);
	return lines;
}

/**
 * Returns the note body with the drawing's PNG preview and `.bfly` file
 * linked in a `## Butterfly drawing` section.
 *
 * - If the note already references the previous resource IDs, those
 *   references are rewritten in place (preserving where the user put them).
 * - Otherwise, if a drawing section already exists, the first image and
 *   `.bfly` references inside it are replaced, or missing lines inserted.
 * - Otherwise, a new section is appended at the end of the note.
 *
 * Applying the same drawing twice leaves the body unchanged.
 */
export function upsertDrawingSection(
	body: string,
	drawing: { bflyResourceId: string; pngResourceId?: string | null },
	previous?: DrawingData | null,
): string {
	let result = body ?? '';

	const replaceRef = (from: string | null | undefined, to: string | null | undefined): boolean => {
		if (!from || !to || from === to) return false;
		const before = result;
		result = result.split(resourceRef(from)).join(resourceRef(to));
		return result !== before;
	};

	replaceRef(previous?.bflyResourceId, drawing.bflyResourceId);
	if (drawing.pngResourceId) replaceRef(previous?.pngResourceId, drawing.pngResourceId);

	const hasBflyRef = result.includes(resourceRef(drawing.bflyResourceId));
	const hasPngRef = !drawing.pngResourceId || result.includes(resourceRef(drawing.pngResourceId));
	if (hasBflyRef && hasPngRef) return result;

	const lines = result.split('\n');
	const headingIndex = lines.findIndex((line) => line.trim() === DRAWING_HEADING);

	if (headingIndex >= 0) {
		let sectionEnd = lines.length;
		for (let i = headingIndex + 1; i < lines.length; i++) {
			if (/^#{1,6}\s/.test(lines[i].trim())) {
				sectionEnd = i;
				break;
			}
		}

		let insertedPng = false;
		let insertedBfly = false;
		for (let i = headingIndex + 1; i < sectionEnd; i++) {
			if (!insertedPng && drawing.pngResourceId && lines[i].includes('![') && lines[i].includes(resourceRef(''))) {
				lines[i] = lines[i].replace(/:\/[^\s)]+/, resourceRef(drawing.pngResourceId));
				insertedPng = true;
			}
			if (!insertedBfly && lines[i].includes('](') && !lines[i].includes('![') && /:\/[^\s)]+/.test(lines[i])) {
				lines[i] = lines[i].replace(/:\/[^\s)]+/, resourceRef(drawing.bflyResourceId));
				insertedBfly = true;
			}
		}

		const toInsert: string[] = [];
		if (drawing.pngResourceId && !insertedPng && !hasPngRef) {
			toInsert.push(`![Butterfly drawing](${resourceRef(drawing.pngResourceId)})`);
		}
		if (!insertedBfly && !hasBflyRef) {
			toInsert.push(`[Butterfly drawing (.bfly)](${resourceRef(drawing.bflyResourceId)})`);
		}
		if (toInsert.length) {
			lines.splice(headingIndex + 1, 0, '', ...toInsert);
		}
		return lines.join('\n');
	}

	const section = [DRAWING_HEADING, '', ...drawingSectionLines(drawing)].join('\n');
	if (!result.trim()) return `${section}\n`;
	const separator = result.endsWith('\n\n') ? '' : result.endsWith('\n') ? '\n' : '\n\n';
	return `${result}${separator}${section}\n`;
}
