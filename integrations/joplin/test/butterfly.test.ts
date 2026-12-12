import assert from 'node:assert/strict';
import { describe, test } from 'node:test';
import {
	buildEmbedUrl,
	embedOrigin,
	bytesToBase64,
	base64ToBytes,
	bytesFromEmbedMessage,
	sanitizeFileName,
	parseDrawingData,
	upsertDrawingSection,
	DEFAULT_EMBED_URL,
} from '../src/butterfly';

describe('buildEmbedUrl', () => {
	test('adds the plugin embed defaults', () => {
		const url = new URL(buildEmbedUrl(DEFAULT_EMBED_URL));
		assert.equal(url.searchParams.get('save'), 'true');
		assert.equal(url.searchParams.get('editable'), 'true');
		assert.equal(url.searchParams.get('fullScreen'), 'layoutOnly');
		assert.equal(url.searchParams.get('language'), 'user');
	});

	test('keeps explicitly configured options and sets fileName', () => {
		const url = new URL(buildEmbedUrl('https://example.com/embed?save=false&language=system', 'My note.bfly'));
		assert.equal(url.searchParams.get('save'), 'false');
		assert.equal(url.searchParams.get('language'), 'system');
		assert.equal(url.searchParams.get('fileName'), 'My note.bfly');
	});

	test('rejects an invalid URL', () => {
		assert.throws(() => buildEmbedUrl('not a url'), /Invalid Butterfly embed URL/);
		assert.equal(embedOrigin('not a url'), null);
		assert.equal(embedOrigin('https://web.butterfly.linwood.dev/embed?save=true'), 'https://web.butterfly.linwood.dev');
	});
});

describe('base64 round-trip', () => {
	test('round-trips every byte value and larger buffers', () => {
		const all = Uint8Array.from({ length: 256 }, (_, i) => i);
		assert.deepEqual(base64ToBytes(bytesToBase64(all)), all);

		const large = new Uint8Array(10000);
		for (let i = 0; i < large.length; i++) large[i] = (i * 37) % 256;
		assert.deepEqual(base64ToBytes(bytesToBase64(large)), large);
		assert.deepEqual(base64ToBytes(bytesToBase64(new Uint8Array(0))), new Uint8Array(0));
	});
});

describe('bytesFromEmbedMessage', () => {
	test('handles the shapes the embed can send', () => {
		assert.deepEqual(bytesFromEmbedMessage([1, 2, 255]), Uint8Array.from([1, 2, 255]));
		assert.deepEqual(bytesFromEmbedMessage(new Uint8Array([9, 8])), Uint8Array.from([9, 8]));
		assert.deepEqual(bytesFromEmbedMessage(new Uint8Array([1, 2]).buffer), Uint8Array.from([1, 2]));
		assert.deepEqual(bytesFromEmbedMessage(new Uint16Array([3, 4])), new Uint8Array(new Uint16Array([3, 4]).buffer));
		assert.deepEqual(bytesFromEmbedMessage({ 0: 5, 1: 6 }), Uint8Array.from([5, 6]));
	});

	test('returns undefined for non-byte payloads', () => {
		assert.equal(bytesFromEmbedMessage(null), undefined);
		assert.equal(bytesFromEmbedMessage(undefined), undefined);
		assert.equal(bytesFromEmbedMessage('text'), undefined);
		assert.equal(bytesFromEmbedMessage({ x: 1 }), undefined);
	});
});

describe('sanitizeFileName', () => {
	test('builds a .bfly display name from a note title', () => {
		assert.equal(sanitizeFileName('Weekly plan'), 'Weekly plan.bfly');
		assert.equal(sanitizeFileName('a/b: c?.bfly'), 'a b c.bfly');
		assert.equal(sanitizeFileName('  '), 'Untitled drawing.bfly');
		assert.equal(sanitizeFileName(undefined), 'Untitled drawing.bfly');
	});
});

describe('parseDrawingData', () => {
	test('validates stored drawing data', () => {
		assert.deepEqual(
			parseDrawingData({ bflyResourceId: 'a', pngResourceId: 'b', viewState: { x: 0, y: 0, zoom: 1, rotation: 0 } }),
			{ bflyResourceId: 'a', pngResourceId: 'b', viewState: { x: 0, y: 0, zoom: 1, rotation: 0 } },
		);
		assert.equal(parseDrawingData(null), null);
		assert.equal(parseDrawingData({}), null);
		assert.equal(parseDrawingData('nope'), null);
		assert.equal(parseDrawingData({ bflyResourceId: 42 }), null);
	});
});

describe('upsertDrawingSection', () => {
	const drawing = { bflyResourceId: 'bfly1', pngResourceId: 'png1' };

	test('appends a section to an existing note', () => {
		assert.equal(
			upsertDrawingSection('Hello\n', drawing),
			'Hello\n\n## Butterfly drawing\n\n![Butterfly drawing](:/png1)\n[Butterfly drawing (.bfly)](:/bfly1)\n',
		);
	});

	test('creates a section in an empty note', () => {
		assert.equal(
			upsertDrawingSection('', drawing),
			'## Butterfly drawing\n\n![Butterfly drawing](:/png1)\n[Butterfly drawing (.bfly)](:/bfly1)\n',
		);
	});

	test('without a PNG preview only links the .bfly file', () => {
		assert.equal(
			upsertDrawingSection('Note', { bflyResourceId: 'bfly1', pngResourceId: null }),
			'Note\n\n## Butterfly drawing\n\n[Butterfly drawing (.bfly)](:/bfly1)\n',
		);
	});

	test('rewrites previous resource references in place', () => {
		const body = 'Intro ![Butterfly drawing](:/png0) middle\n\n[old](:/bfly0)\n';
		assert.equal(
			upsertDrawingSection(body, drawing, { bflyResourceId: 'bfly0', pngResourceId: 'png0' }),
			'Intro ![Butterfly drawing](:/png1) middle\n\n[old](:/bfly1)\n',
		);
	});

	test('replaces references inside an existing section when previous IDs are unknown', () => {
		const body = '# Title\n\n## Butterfly drawing\n\n![Butterfly drawing](:/oldpng)\n[Butterfly drawing (.bfly)](:/oldbfly)\n\n## Next\n\ntext\n';
		assert.equal(
			upsertDrawingSection(body, drawing),
			'# Title\n\n## Butterfly drawing\n\n![Butterfly drawing](:/png1)\n[Butterfly drawing (.bfly)](:/bfly1)\n\n## Next\n\ntext\n',
		);
	});

	test('inserts missing lines into an existing empty section', () => {
		assert.equal(
			upsertDrawingSection('## Butterfly drawing\n', drawing),
			'## Butterfly drawing\n\n![Butterfly drawing](:/png1)\n[Butterfly drawing (.bfly)](:/bfly1)\n',
		);
	});

	test('is idempotent for the same drawing', () => {
		const once = upsertDrawingSection('Hello\n', drawing);
		assert.equal(upsertDrawingSection(once, drawing, drawing), once);
		assert.equal(upsertDrawingSection(once, drawing), once);
	});
});
