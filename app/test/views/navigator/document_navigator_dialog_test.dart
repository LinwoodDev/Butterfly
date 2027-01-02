import 'dart:math';

import 'package:archive/archive.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/editor_session.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/dialogs/packs/components.dart';
import 'package:butterfly/handlers/handler.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/services/document_state.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/views/navigator/view.dart';
import 'package:butterfly/widgets/editable_list_tile.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/material_leap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../helpers/mocks.dart';

typedef _NavigatorHarness = ({
  DocumentBloc bloc,
  EditorController editorController,
  MockButterflyFileSystem fileSystem,
});

class _WidgetPackFileSystem extends TypedKeyFileSystem<NoteData> {
  _WidgetPackFileSystem()
    : super.raw(
        MockKeyFileSystem(),
        config: const MockFileSystemConfig(),
        onEncode: encodeNoteData,
        onDecode: decodeNoteData,
      );

  // Stream-backed enumeration can wait on real events in widget tests.
  @override
  Future<List<FileSystemFile<NoteData>>> getFiles() async {
    final files = <FileSystemFile<NoteData>>[];
    for (final key in await getKeys()) {
      final pack = await getFile(key);
      if (pack != null) {
        files.add(FileSystemFile(AssetLocation(path: key), data: pack));
      }
    }
    return files;
  }
}

class _WidgetFileSystem extends MockButterflyFileSystem {
  final _packSystem = _WidgetPackFileSystem();

  @override
  PackFileSystem buildDefaultPackSystem({bool forceRecreate = false}) =>
      _packSystem;

  @override
  PackFileSystem buildPackSystem([
    ExternalStorage? storage,
    bool forceRecreate = false,
  ]) => _packSystem;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<_NavigatorHarness> pumpNavigator(
    WidgetTester tester, {
    required NavigatorPage page,
    required bool asDialog,
    bool showNavigatorPreviews = false,
    bool addComponentPack = false,
    List<Waypoint> waypoints = const [Waypoint('Home', Point(250, 150), 1)],
  }) async {
    final fileSystem = _WidgetFileSystem();
    final settingsCubit = fileSystem.settingsCubit as MockSettingsCubit;
    when(() => settingsCubit.state).thenReturn(
      ButterflySettings(
        autosave: false,
        showNavigatorPreviews: showNavigatorPreviews,
      ),
    );
    when(() => settingsCubit.stream).thenAnswer((_) => const Stream.empty());

    if (addComponentPack) {
      final packSystem = fileSystem.buildDefaultPackSystem();
      await packSystem.initialize();
      final pack = DocumentDefaults.createPack().setComponent(
        'Star',
        const ButterflyComponent(),
      );
      await packSystem.createFile('test-pack.bfly', pack);
    }

    final firstPage = DocumentPage(
      layers: [
        DocumentLayer(id: 'bottom', name: 'Bottom'),
        DocumentLayer(id: 'top', name: 'Top'),
      ],
      waypoints: waypoints,
      areas: const [
        Area(name: 'Area A', width: 200, height: 100, position: Point(0, 0)),
        Area(name: 'Area B', width: 200, height: 100, position: Point(300, 0)),
        Area(
          name: 'Folder/Child/Nested Area',
          width: 200,
          height: 100,
          position: Point(600, 0),
        ),
      ],
    );

    var data = NoteData(Archive());
    String firstPageId;
    (data, firstPageId) = data.setPage(firstPage, 'First');
    (data, _) = data.setPage(
      DocumentPage(
        layers: [DocumentLayer(id: 'second-layer')],
        areas: const [
          Area(
            name: 'Far',
            width: 100,
            height: 50,
            position: Point(10000, 10000),
          ),
        ],
      ),
      'Second',
    );
    (data, _) = data.setPage(
      DocumentPage(layers: [DocumentLayer(id: 'nested-layer')]),
      'Section/Nested',
    );

    final transform = TransformCubit(1);
    final session = page != NavigatorPage.areas
        ? null
        : EditorSessionCubit(
            service: DocumentStateService(
              fileSystem.buildDocumentStateSystem(),
            ),
            transformCubit: transform,
            initialState: PersistedDocumentState(
              pageName: firstPageId,
              pageCameras: const {
                '1.Second': PersistedCameraState(zoom: 2, rotation: pi / 2),
              },
            ),
          );
    final editorController = EditorController(
      settingsCubit,
      transform,
      CameraViewport.unbaked(width: 400, height: 400),
      editorSessionCubit: session,
    );
    editorController.rendererCubit.enableDirectRendering();
    editorController.viewCubit.setNavigator(page: page);

    final windowCubit = WindowCubit(fullScreen: false);
    final bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'navigator-test.bfly'),
      null,
      firstPage,
      firstPageId,
    );
    addTearDown(() async {
      await session?.close();
      await bloc.close();
      await editorController.close();
      await windowCubit.close();
    });

    Widget wrapProviders(Widget child) {
      return MultiRepositoryProvider(
        providers: [
          RepositoryProvider<ButterflyFileSystem>.value(value: fileSystem),
          RepositoryProvider<EditorController>.value(value: editorController),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<SettingsCubit>.value(value: settingsCubit),
            BlocProvider.value(value: bloc),
            BlocProvider.value(value: editorController.transformCubit),
            BlocProvider.value(value: editorController.rendererCubit),
            BlocProvider.value(value: editorController.toolCubit),
            BlocProvider.value(value: editorController.inputCubit),
            BlocProvider.value(value: editorController.saveCubit),
            BlocProvider.value(value: editorController.viewCubit),
          ],
          child: child,
        ),
      );
    }

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          LeapLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        initialRoute: asDialog ? '/' : '/panel',
        routes: {
          '/panel': (_) => wrapProviders(
            const Scaffold(
              body: SizedBox(
                width: 500,
                child: DocumentNavigator(asDialog: false),
              ),
            ),
          ),
        },
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) =>
                    wrapProviders(const DocumentNavigator(asDialog: true)),
              ),
              child: const Text('Open navigator'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    if (asDialog) {
      await tester.tap(find.text('Open navigator'));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentNavigator), findsOneWidget);
    }

    return (
      bloc: bloc,
      editorController: editorController,
      fileSystem: fileSystem,
    );
  }

  Future<void> tapEditableTile(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
  }

  testWidgets('waypoint add and rename reject duplicate names', (tester) async {
    final harness = await pumpNavigator(
      tester,
      page: .waypoints,
      asDialog: true,
    );
    final bloc = harness.bloc;
    final home = bloc.state.page!.waypoints.single;
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Home');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create').last);
    await tester.pumpAndSettle();
    expect(find.text('This element already exists'), findsOneWidget);
    expect(bloc.state.page!.waypoints, [home]);
    await tester.enterText(find.byType(TextFormField), 'Second');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create').last);
    await tester.pumpAndSettle();
    final second = bloc.state.page!.waypoints.last;
    expect(second.name, 'Second');
    final tile = find.widgetWithText(EditableListTile, 'Second');
    await tester.tap(tile);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(tile);
    await tester.pumpAndSettle();
    final input = find.descendant(
      of: find.byType(EditableListTile),
      matching: find.byType(TextField),
    );
    await tester.enterText(input, 'Home');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(bloc.state.page!.waypoints, [home, second]);
    expect(find.text('Second'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(DocumentNavigator),
        matching: find.text('This element already exists'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('reordering search results uses the document waypoint index', (
    tester,
  ) async {
    const first = Waypoint('Spot A', Point(0, 0));
    const other = Waypoint('Other', Point(10, 20));
    const last = Waypoint('Spot B', Point(20, 40));
    final harness = await pumpNavigator(
      tester,
      page: .waypoints,
      asDialog: false,
      waypoints: [Waypoint.defaultOrigin, first, other, last],
    );
    await tester.enterText(find.byType(SearchBar), 'Spot');
    await tester.pumpAndSettle();
    tester
        .widget<ReorderableListView>(find.byType(ReorderableListView))
        .onReorderItem!(0, 1);
    await tester.pumpAndSettle();
    expect(harness.bloc.state.page!.waypoints, [
      Waypoint.defaultOrigin,
      other,
      last,
      first,
    ]);
  });

  testWidgets('resetting a custom origin updates the waypoint and camera', (
    tester,
  ) async {
    final harness = await pumpNavigator(
      tester,
      page: .waypoints,
      asDialog: true,
      waypoints: const [Waypoint(null, Point(10, 20), 2)],
    );
    harness.editorController.transformCubit.move(const Offset(50, 50));
    await tester.tap(find.byTooltip('Actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Reset'));
    await tester.pumpAndSettle();
    expect(
      harness.bloc.state.page!.getOriginWaypoint(),
      Waypoint.defaultOrigin,
    );
    expect(harness.editorController.transformCubit.state.position, Offset.zero);
  });

  testWidgets('a legacy waypoint collision never removes both destinations', (
    tester,
  ) async {
    const first = Waypoint('Spot', Point(0, 0), 1);
    const second = Waypoint('Spot', Point(10, 20), 2);
    final harness = await pumpNavigator(
      tester,
      page: .waypoints,
      asDialog: true,
      waypoints: [first, second],
    );
    expect(find.text('Spot'), findsNWidgets(2));
    expect(find.widgetWithText(EditableListTile, 'Spot'), findsOneWidget);
    harness.bloc.add(const WaypointRemoved('Spot'));
    await tester.pumpAndSettle();
    expect(harness.bloc.state.page!.waypoints, [second]);
    expect(find.widgetWithText(EditableListTile, 'Spot'), findsOneWidget);
  });

  testWidgets('area names must be unique within a page', (tester) async {
    await pumpNavigator(tester, page: .areas, asDialog: false);
    final tile = tester.widget<EditableListTile>(
      find.widgetWithText(EditableListTile, 'Area A'),
    );
    expect(tile.validator!('Area A'), isNull);
    expect(tile.validator!('Area B'), isNotNull);
  });

  testWidgets('a cross-page area jump restores the page before centering', (
    tester,
  ) async {
    final harness = await pumpNavigator(tester, page: .areas, asDialog: false);
    final transform = harness.editorController.transformCubit;
    final bloc = harness.bloc;
    transform.teleport(const Offset(70, 30), 1.5);
    await tester.tap(
      find.byWidgetPredicate((w) => w is IconButton && w.tooltip == 'Pages'),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Far'));
    await tapEditableTile(tester, find.text('Far'));
    expect(bloc.state.currentArea?.name, 'Far');
    expect(transform.state.rotation, closeTo(pi / 2, 1e-8));
    final position = transform.state.globalToLocal(const Offset(10050, 10025));
    expect(position.dx, closeTo(200, 1e-8));
    expect(position.dy, closeTo(200, 1e-8));
    bloc.add(const PageChanged('0.First'));
    await tester.pumpAndSettle();
    expect(transform.state.position, const Offset(70, 30));
    expect(transform.state.size, 1.5);
  });

  testWidgets('inserting pages preserves existing camera positions', (
    tester,
  ) async {
    final harness = await pumpNavigator(tester, page: .areas, asDialog: false);
    final transform = harness.editorController.transformCubit;
    transform.teleport(const Offset(90, 120), 3);
    final page = harness.bloc.state.page;
    harness.bloc.add(
      PagesAdded([PageAddedDetails(name: 'Inserted', index: 0, page: page)]),
    );
    await tester.pumpAndSettle();
    harness.bloc.add(const PageChanged('1.First'));
    await tester.pumpAndSettle();
    expect(transform.state.position, const Offset(90, 120));
    expect(transform.state.size, 3);
  });

  group('DocumentNavigator dialog auto-close', () {
    testWidgets('closes dialog when selecting a page', (tester) async {
      final harness = await pumpNavigator(tester, page: .pages, asDialog: true);

      await tapEditableTile(tester, find.text('Second'));

      expect(find.byType(DocumentNavigator), findsNothing);
      final state = harness.bloc.state as DocumentLoadSuccess;
      expect(state.pageName, harness.bloc.state.data!.getPages(true)[1]);
    });

    testWidgets('keeps dialog open when opening a page folder', (tester) async {
      final harness = await pumpNavigator(tester, page: .pages, asDialog: true);
      final initialPage = harness.bloc.state.pageName;

      await tapEditableTile(tester, find.text('Section'));

      expect(find.byType(DocumentNavigator), findsOneWidget);
      expect(find.text('Nested'), findsOneWidget);
      expect(harness.bloc.state.pageName, initialPage);
    });

    testWidgets('keeps dialog open when toggling pages in selection mode', (
      tester,
    ) async {
      await pumpNavigator(tester, page: .pages, asDialog: true);

      await tester.longPress(find.byIcon(PhosphorIconsLight.file).first);
      await tester.pumpAndSettle();
      expect(find.byType(Checkbox), findsWidgets);

      await tapEditableTile(tester, find.text('Second'));

      expect(find.byType(DocumentNavigator), findsOneWidget);
    });

    testWidgets('keeps side panel open when selecting a page', (tester) async {
      final harness = await pumpNavigator(
        tester,
        page: .pages,
        asDialog: false,
      );

      await tapEditableTile(tester, find.text('Second'));

      expect(find.byType(DocumentNavigator), findsOneWidget);
      final state = harness.bloc.state as DocumentLoadSuccess;
      expect(state.pageName, harness.bloc.state.data!.getPages(true)[1]);
    });

    testWidgets('closes dialog when tapping Origin waypoint', (tester) async {
      final harness = await pumpNavigator(
        tester,
        page: .waypoints,
        asDialog: true,
      );
      harness.editorController.transformCubit.move(const Offset(50, 50));

      await tester.tap(find.text('Origin'));
      await tester.pumpAndSettle();

      expect(find.byType(DocumentNavigator), findsNothing);
      expect(
        harness.editorController.transformCubit.state.position,
        Offset.zero,
      );
    });

    testWidgets('closes dialog when tapping a custom waypoint', (tester) async {
      final harness = await pumpNavigator(
        tester,
        page: .waypoints,
        asDialog: true,
      );

      await tapEditableTile(tester, find.text('Home'));

      expect(find.byType(DocumentNavigator), findsNothing);
      expect(
        harness.editorController.transformCubit.state.position,
        const Offset(250, 150),
      );
    });

    testWidgets('keeps side panel open when tapping a waypoint', (
      tester,
    ) async {
      final harness = await pumpNavigator(
        tester,
        page: .waypoints,
        asDialog: false,
      );

      await tapEditableTile(tester, find.text('Home'));

      expect(find.byType(DocumentNavigator), findsOneWidget);
      expect(
        harness.editorController.transformCubit.state.position,
        const Offset(250, 150),
      );
    });

    testWidgets('closes dialog when navigating to an area', (tester) async {
      final harness = await pumpNavigator(tester, page: .areas, asDialog: true);

      await tapEditableTile(tester, find.text('Area B'));

      expect(find.byType(DocumentNavigator), findsNothing);
      final state = harness.bloc.state as DocumentLoadSuccess;
      expect(state.currentArea?.name, 'Area B');
    });

    testWidgets('keeps dialog open when opening an area folder', (
      tester,
    ) async {
      await pumpNavigator(tester, page: .areas, asDialog: true);

      await tester.tap(find.text('Folder'));
      await tester.pumpAndSettle();

      expect(find.byType(DocumentNavigator), findsOneWidget);
      await tester.tap(find.text('Child'));
      await tester.pumpAndSettle();
      expect(find.text('Nested Area'), findsOneWidget);
    });

    testWidgets('keeps dialog open when exiting the active area', (
      tester,
    ) async {
      final harness = await pumpNavigator(tester, page: .areas, asDialog: true);
      harness.bloc.add(
        CurrentAreaChanged('Area A', pageName: harness.bloc.state.pageName),
      );
      await tester.pumpAndSettle();

      await tapEditableTile(tester, find.byIcon(PhosphorIconsLight.signOut));

      expect(find.byType(DocumentNavigator), findsOneWidget);
      final state = harness.bloc.state as DocumentLoadSuccess;
      expect(state.currentArea, isNull);
    });

    testWidgets('keeps side panel open when navigating to an area', (
      tester,
    ) async {
      final harness = await pumpNavigator(
        tester,
        page: .areas,
        asDialog: false,
      );

      await tapEditableTile(tester, find.text('Area B'));

      expect(find.byType(DocumentNavigator), findsOneWidget);
      final state = harness.bloc.state as DocumentLoadSuccess;
      expect(state.currentArea?.name, 'Area B');
    });

    testWidgets('closes dialog when explicitly selecting a layer', (
      tester,
    ) async {
      final harness = await pumpNavigator(
        tester,
        page: .layers,
        asDialog: true,
      );
      expect((harness.bloc.state as DocumentLoadSuccess).currentLayer, 'top');

      await tapEditableTile(tester, find.text('Bottom'));

      expect(find.byType(DocumentNavigator), findsNothing);
      final state = harness.bloc.state as DocumentLoadSuccess;
      expect(state.currentLayer, 'bottom');
    });

    testWidgets('keeps dialog open when creating a layer via FAB', (
      tester,
    ) async {
      final harness = await pumpNavigator(
        tester,
        page: .layers,
        asDialog: true,
      );
      final initialCount =
          (harness.bloc.state as DocumentLoadSuccess).page.layers.length;

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.byType(DocumentNavigator), findsOneWidget);
      final state = harness.bloc.state as DocumentLoadSuccess;
      expect(state.page.layers, hasLength(initialCount + 1));
    });

    testWidgets('keeps dialog open when toggling layer visibility', (
      tester,
    ) async {
      final harness = await pumpNavigator(
        tester,
        page: .layers,
        asDialog: true,
      );

      await tapEditableTile(tester, find.byIcon(PhosphorIconsLight.eye).first);

      expect(find.byType(DocumentNavigator), findsOneWidget);
      final state = harness.bloc.state as DocumentLoadSuccess;
      expect(state.invisibleLayers, isNotEmpty);
    });

    testWidgets('keeps dialog open when selecting layers in selection mode', (
      tester,
    ) async {
      await pumpNavigator(tester, page: .layers, asDialog: true);

      final topSubtitle = find
          .descendant(
            of: find.byKey(const ValueKey('top')),
            matching: find.byType(Text),
          )
          .last;
      await tester.longPress(topSubtitle);
      await tester.pumpAndSettle();
      expect(find.byType(Checkbox), findsWidgets);

      await tapEditableTile(tester, find.text('Bottom'));

      expect(find.byType(DocumentNavigator), findsOneWidget);
    });

    testWidgets('keeps side panel open when selecting a layer', (tester) async {
      final harness = await pumpNavigator(
        tester,
        page: .layers,
        asDialog: false,
      );
      expect((harness.bloc.state as DocumentLoadSuccess).currentLayer, 'top');

      await tapEditableTile(tester, find.text('Bottom'));

      expect(find.byType(DocumentNavigator), findsOneWidget);
      final state = harness.bloc.state as DocumentLoadSuccess;
      expect(state.currentLayer, 'bottom');
    });

    testWidgets('closes dialog when selecting a component stamp', (
      tester,
    ) async {
      final harness = await pumpNavigator(
        tester,
        page: .components,
        asDialog: true,
        addComponentPack: true,
      );

      expect(find.byType(ComponentCard), findsOneWidget);
      await tester.tap(find.byType(ComponentCard));
      await tester.pumpAndSettle();

      expect(find.byType(DocumentNavigator), findsNothing);
      expect(
        harness.editorController.toolCubit.state.temporaryHandler,
        isA<StampHandler>(),
      );
    });

    testWidgets('keeps side panel open when selecting a component stamp', (
      tester,
    ) async {
      final harness = await pumpNavigator(
        tester,
        page: .components,
        asDialog: false,
        addComponentPack: true,
      );

      expect(find.byType(ComponentCard), findsOneWidget);
      await tester.tap(find.byType(ComponentCard));
      await tester.pumpAndSettle();

      expect(find.byType(DocumentNavigator), findsOneWidget);
      expect(
        harness.editorController.toolCubit.state.temporaryHandler,
        isA<StampHandler>(),
      );
    });
  });
}
