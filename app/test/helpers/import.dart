import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/material_leap.dart';
import 'package:mocktail/mocktail.dart';

import 'mocks.dart';

Future<DocumentBloc> openImportEditor(
  WidgetTester tester,
  NoteData document,
) async {
  final settings = MockSettingsCubit();
  when(() => settings.state)
      .thenReturn(const ButterflySettings(autosave: false));
  when(() => settings.stream).thenAnswer((_) => const Stream.empty());
  final window = WindowCubit(fullScreen: false);
  final controller = EditorController(
    settings,
    TransformCubit(1),
    CameraViewport.unbaked(),
  );
  addTearDown(window.close);
  addTearDown(controller.close);
  // Importing image and PDF assets uses background isolates.
  final bloc = (await tester.runAsync(
    () async => DocumentBloc(
      MockButterflyFileSystem(settingsCubit: settings),
      controller,
      window,
      document,
      const AssetLocation(path: 'Destination.bfly'),
    ),
  ))!;
  addTearDown(bloc.close);
  return bloc;
}
