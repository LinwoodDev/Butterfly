import 'package:archive/archive.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/services/asset.dart';
import 'package:butterfly/services/batch_export.dart';
import 'package:butterfly/services/font.dart';
import 'package:butterfly/services/pdf_annotations.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/widgets.dart';
import 'package:lw_sysapi/lw_sysapi.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:pdfrx_plus/pdfrx_plus.dart';

/// Also runnable as a standalone Flutter Web target to exercise release assets.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await checkPdfWorker();
  const status = 'PDF worker integration passed';
  debugPrint(status);
  runApp(const Text(status, textDirection: TextDirection.ltr));
}

Future<void> checkPdfWorker() async {
  final outline = await SysAPI.getTextOutline(
    'Office 80',
    family: 'Roboto',
    weight: 400,
    fontData: await FontService.fontData('Roboto'),
  );
  if (outline == null || outline.isEmpty) {
    throw StateError('Missing bundled font outlines');
  }
  configurePdfrxPlus();
  await pdfrxFlutterInitialize();
  await initializePdfrxPlus();
  await Future.wait(
    List.generate(3, (i) async {
      final doc = await PdfDocument.createNew(sourceName: 'edit-$i.pdf');
      try {
        final page = await doc.editor.addPage(width: 100, height: 100);
        await page.addObjects([
          PdfDrawText(
            'hello$i',
            transform: const PdfAffineTransform.translation(20, 50),
          ),
          PdfAddAnnotation(
            PdfAnnotationSpec(
              type: PdfAnnotationType.text,
              bounds: const PdfRect(10, 30, 30, 10),
              content: 'note$i',
            ),
          ),
        ]);
        final copy = await PdfDocument.openData(await doc.encodePdf());
        try {
          final p = copy.pages.single;
          if (!(await p.loadText())!.fullText.contains('hello$i') ||
              (await p.loadAnnotationDetails()).single.metadata.content !=
                  'note$i') {
            throw StateError('Wrong content after reopening document $i');
          }
          await copy.editor.removeAnnotation(0, 0);
          if ((await copy.pages.single.loadAnnotationDetails()).isNotEmpty) {
            throw StateError('Could not remove annotation in document $i');
          }
          if (i == 0) await _checkVectorExport(copy);
        } finally {
          await copy.dispose();
        }
      } finally {
        await doc.dispose();
      }
    }),
  );
}

Future<void> _checkVectorExport(PdfDocument original) async {
  final (note, path) = NoteData(Archive())
      .importPdf(await original.encodePdf());
  final assets = AssetService(maxImageCacheBytes: 0);
  final writer = VectorPdfWriter(note, assets, .vector);
  const side = 100 * 96 / 72;
  final annotations = await PdfAnnotations.read(original.pages.single);
  final range = (await annotations.text).getRangeFromAB(0, 4);
  if (range.text != 'hello') throw StateError('PDF text selection failed');
  final pdf = PdfElement(source: path, width: side, height: side)
      .withAnnotations({
        'new:highlight': annotations.highlight(range),
        'new:comment': {
          ...annotations.comment(const Offset(35, 60), 'Grüße'),
          'color': 0xff2255cc,
        },
        'new:ink': annotations.ink(const [
          Offset(5, 70),
          Offset(12, 75),
          Offset(18, 70),
        ], width: 3.5),
      });
  final viewport = CameraViewport.unbaked(
    unbakedElements: [
      PdfRenderer(pdf),
      SvgRenderer(
        SvgElement(
          source: Uri.dataFromString(
            '<svg width="80" height="30">'
            '<defs><linearGradient id="g"><stop offset="0" stop-color="red"/>'
            '<stop offset="1" stop-color="blue"/></linearGradient></defs>'
            '<rect width="80" height="30" fill="url(#g)"/>'
            '<circle cx="10" cy="10" r="8" fill="blue"/>'
            '<text x="20" y="20" font-size="10" font-family="Roboto">SVG</text>'
            '</svg>',
            mimeType: 'image/svg+xml',
          ).toString(),
          width: 80,
          height: 30,
        ),
      ),
      PenRenderer(
        PenElement(
          points: const [
            PathPoint(10, 10),
            PathPoint(30, 40),
            PathPoint(60, 40),
          ],
          property: const PenProperty(strokeWidth: 3),
        ),
      ),
    ],
  );
  try {
    for (final width in [side, side * 2]) {
      await writer.addPage(
        ImageExportOptions(width: width, height: side),
        viewport,
        (_, _) => throw StateError('Unexpected raster fallback'),
      );
    }
    final saved = await PdfDocument.openData(await writer.encode('vector.pdf'));
    try {
      if (saved.pages.length != 2) throw StateError('Missing PDF pages');
      for (final page in saved.pages) {
        final notes = await page.loadAnnotationDetails();
        if (!notes.any(
              (n) =>
                  n.metadata.content == 'Grüße' &&
                  n.color.blue == 204 &&
                  n.color.red == 34,
            ) ||
            !notes.any(
              (n) =>
                  n.type == PdfAnnotationType.highlight &&
                  n.quadPoints.isNotEmpty,
            ) ||
            !notes.any(
              (n) =>
                  n.inkStrokes.isNotEmpty &&
                  n.hasAppearance &&
                  n.inkWidth == 3.5,
            )) {
          throw StateError('Missing PDF comment, highlight or ink');
        }
        final objects = await page.loadPageObjects();
        final content = (await page.loadText())!.fullText;
        if (objects.where((o) => o.type == 2).length < 2 ||
            !objects.any((o) => o.type == 5) ||
            objects.any((o) => o.type == 3) ||
            !content.contains('SVG') ||
            !content.contains('hello0')) {
          throw StateError('Vector export lost SVG, ink or text');
        }
      }
    } finally {
      await saved.dispose();
    }
  } finally {
    for (final renderer in viewport.unbakedElements) {
      renderer.dispose();
    }
    await writer.dispose();
    await assets.dispose();
  }
}
