import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/services/recognition/ink.dart';
import 'package:butterfly/services/recognition/store.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_handwriting/lw_handwriting.dart' show BackgroundRecognition;
import 'package:material_leap/material_leap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart' show Mock, when;

const localModel = InstalledModel(
  id: 'local',
  name: 'Local',
  profile: 'ctc-strokes-v1',
  languages: [],
  size: 12,
);

class MockModelStore extends Mock implements RecognitionModelStore {
  MockModelStore([List<InstalledModel> models = const [localModel]]) {
    when(list).thenAnswer((_) async => models.toList());
  }
}

class FakeRecognizer extends Fake implements BackgroundRecognition {
  final Future<String> Function(InkLine) onRecognize;
  int prepared = 0;

  FakeRecognizer(this.onRecognize);

  @override
  Future<HandwritingModel> prepare(String modelId) async {
    prepared++;
    return const HandwritingModel(
      profile: 'ctc-strokes-v1',
      vocabulary: ['', 'a'],
      height: 1,
      maxWidth: 1024,
    );
  }

  @override
  Future<String> recognize(covariant InkLine line) => onRecognize(line);

  @override
  void close() {}
}

class InkState extends Fake implements DocumentLoadSuccess {
  @override
  final String pageName = 'page';
  @override
  final String currentLayer;
  @override
  final String currentCollection = '';
  @override
  final DocumentPage page;

  InkState(List<PadElement> elements, {String layer = 'notes'})
    : currentLayer = layer,
      page = DocumentPage(
        layers: [DocumentLayer(id: layer, content: elements)],
      );
}

extension RecognitionTester on WidgetTester {
  Future<BuildContext> pumpRecognition({Widget? body, Size? size}) async {
    if (size != null) {
      view.physicalSize = size;
      view.devicePixelRatio = 1;
      addTearDown(view.resetPhysicalSize);
      addTearDown(view.resetDevicePixelRatio);
    }
    await pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          LeapLocalizations.delegate,
        ],
        home: Scaffold(body: body),
      ),
    );
    await pumpAndSettle();
    return element(find.byType(Scaffold).first);
  }

  Future<void> tapAndSettle(Finder target) async {
    await ensureVisible(target);
    await tap(target);
    await pumpAndSettle();
  }
}
