import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/dialogs/export/batch.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/services/batch_export.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_leap/material_leap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Bloc extends Mock implements DocumentBloc {}

class _State extends Mock implements DocumentLoaded {}

class _Controller extends Mock implements EditorController {}

class _Renderer extends Mock implements RendererCubit {}

class _Image extends Mock implements ui.Image {}

void main() {
  setUpAll(
    () => registerFallbackValue(const ImageExportOptions(width: 1, height: 1)),
  );

  for (final format in [ExportFormat.png, ExportFormat.svg, ExportFormat.pdf]) {
    for (final closeDialog in [false, if (format == .png) true]) {
      testWidgets(
        '${format.label} export preview discards stale renders${closeDialog ? ' after closing' : ''}',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(1100, 850);
          addTearDown(() {
            tester.view.resetDevicePixelRatio();
            tester.view.resetPhysicalSize();
          });
          await tester.binding.setSurfaceSize(const Size(1100, 850));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          final bloc = _Bloc();
          final state = _State();
          final controller = _Controller();
          final renderer = _Renderer();
          final transform = TransformCubit(1);
          addTearDown(transform.close);
          when(() => controller.transformCubit).thenReturn(transform);
          when(() => state.pageName).thenReturn('Studies');
          when(() => state.metadata).thenReturn(
            const FileMetadata(type: NoteFileType.document, name: 'Test'),
          );
          final document = NoteData(Archive());
          const page = DocumentPage();
          const info = DocumentInfo();
          final renders = <Completer<ui.Image?>>[];
          when(() => bloc.state).thenReturn(state);
          when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
          when(() => bloc.editorController).thenReturn(controller);
          when(() => controller.rendererCubit).thenReturn(renderer);
          when(() => state.data).thenReturn(document);
          when(() => state.page).thenReturn(page);
          when(() => state.info).thenReturn(info);
          when(() => state.invisibleLayers).thenReturn({});
          when(
            () => renderer.renderImage(
              controller,
              document,
              page,
              info,
              any(),
              cameraViewport: any(named: 'cameraViewport'),
              invisibleLayers: any(named: 'invisibleLayers'),
              docState: state,
            ),
          ).thenAnswer((_) {
            final render = Completer<ui.Image?>();
            renders.add(render);
            return render.future;
          });

          await tester.pumpWidget(
            BlocProvider<DocumentBloc>.value(
              value: bloc,
              child: MaterialApp(
                localizationsDelegates: const [
                  ...AppLocalizations.localizationsDelegates,
                  LeapLocalizations.delegate,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                home: Scaffold(
                  body: Builder(
                    builder: (context) => TextButton(
                      onPressed: () => showExportDialog(
                        context,
                        format: format == .pdf ? .pdf : null,
                        options: format == .svg
                            ? const SvgExportOptions(
                                width: 123.456789,
                                height: 100,
                              )
                            : const ImageExportOptions(
                                width: 123.456789,
                                height: 100,
                              ),
                      ),
                      child: const Text('Open export'),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Open export'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          expect(
            find.widgetWithText(OutlinedButton, format.label),
            findsOneWidget,
          );
          expect(
            find.text('Export items'),
            format == .pdf ? findsOneWidget : findsNothing,
          );
          expect(
            find.byType(DropdownMenuFormField<PdfExportMode>),
            format == .pdf ? findsOneWidget : findsNothing,
          );
          if (format == .pdf) {
            final menu = find.byKey(const ValueKey('pdf-export-mode'));
            expect(
              tester
                  .widget<DropdownMenuFormField<PdfExportMode>>(menu)
                  .initialValue,
              PdfExportMode.vector,
            );
            await tester.tap(menu);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));
            await tester.tap(find.text('Editable handwriting').hitTestable());
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));
            expect(find.textContaining('Opaque pen strokes'), findsOneWidget);
          }
          expect(renders, hasLength(1));
          expect(
            tester
                .widget<TextField>(find.widgetWithText(TextField, 'Width'))
                .controller!
                .text,
            '123.457',
          );
          expect(
            tester
                .widget<TextField>(find.widgetWithText(TextField, 'Height'))
                .controller!
                .text,
            '100',
          );
          final background = find.widgetWithText(
            CheckboxListTile,
            'Background',
          );
          await tester.ensureVisible(background);
          await tester.tap(background);
          await tester.pump();
          await tester.tap(background);
          await tester.pump();
          if (closeDialog) {
            await tester.pumpWidget(const SizedBox());
          }
          ui.Image image(int width) {
            final image = _Image();
            final png = img.encodePng(img.Image(width: width, height: 2));
            when(() => image.width).thenReturn(width);
            when(() => image.height).thenReturn(2);
            when(() => image.toByteData(format: ui.ImageByteFormat.png))
                .thenAnswer((_) async => ByteData.sublistView(png));
            when(() => image.dispose()).thenReturn(null);
            return image;
          }

          final stale = image(2);
          final latest = closeDialog ? null : image(3);
          final preview = find.descendant(
            of: find.byType(BatchExportDialog),
            matching: find.byType(Image),
          );
          renders.first.complete(stale);
          await tester.pump();
          verify(() => stale.dispose()).called(1);
          if (!closeDialog) {
            // The queued intermediate request is skipped entirely.
            expect(renders, hasLength(2));
            expect(preview, findsNothing);
            renders.last.complete(latest);
            await tester.pump();
            verify(() => latest!.dispose()).called(1);
            expect(
              img
                  .decodePng(
                    (tester.widget<Image>(preview).image as MemoryImage).bytes,
                  )
                  ?.width,
              3,
            );
          } else {
            expect(find.byType(BatchExportDialog), findsNothing);
            expect(renders, hasLength(1));
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
