import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:archive/archive.dart' show Archive, ArchiveFile, ZipEncoder;
import 'package:butterfly/actions/shortcuts.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/api/open.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/dialogs/display_calibration.dart';
import 'package:butterfly/dialogs/file_system/move.dart';
import 'package:butterfly/dialogs/import/add.dart';
import 'package:butterfly/dialogs/import/pages.dart';
import 'package:butterfly/settings/home.dart';
import 'package:butterfly/embed/embedding.dart';
import 'package:butterfly/embed/view_state.dart';
import 'package:butterfly/handlers/handler.dart';
import 'package:butterfly/models/defaults.dart';
import 'package:butterfly/renderers/cursors/label.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly/services/font.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/views/app_bar.dart';
import 'package:butterfly/views/edit.dart';
import 'package:butterfly/views/main.dart';
import 'package:butterfly/views/navigator/view.dart';
import 'package:butterfly/views/toolbar/color.dart';
import 'package:butterfly/views/toolbar/view.dart';
import 'package:butterfly/views/view.dart';
import 'package:butterfly/views/zoom.dart';
import 'package:butterfly/widgets/document_page_preview.dart';
import 'package:butterfly/widgets/context_menu.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:lw_file_system/lw_file_system.dart';
import 'package:lw_sysapi/lw_sysapi.dart';
import 'package:material_leap/material_leap.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mocks.dart';

class _PdfEngine extends Mock implements PdfrxEntryFunctions {}

class _PdfDocument extends Mock implements PdfDocument {}

class _PdfPage extends Mock implements PdfPage {}

class _ReleaseTrackingHandler extends Handler<HandTool> {
  bool pointerUpCalled = false;

  _ReleaseTrackingHandler() : super(HandTool());

  @override
  void onPointerUp(PointerUpEvent event, EventContext context) {
    pointerUpCalled = true;
  }
}

class _TextInputHandler extends Handler<HandTool> {
  _TextInputHandler() : super(HandTool());

  bool editing = false;

  @override
  bool get isEditingText => editing;
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(AssetLocation.empty);
    SharedPreferences.setMockInitialValues({});
    await keybinder.ready;
    FlutterSecureStorage.setMockInitialValues({});
  });

  late MockSettingsCubit settingsCubit;
  late MockButterflyFileSystem fileSystem;
  late WindowCubit windowCubit;
  late GoRouter router;
  late _LifecycleObserver observer;
  late BlocObserver previousObserver;

  setUp(() {
    settingsCubit = MockSettingsCubit();
    fileSystem = MockButterflyFileSystem(settingsCubit: settingsCubit);
    windowCubit = WindowCubit(fullScreen: false);
    observer = _LifecycleObserver();
    previousObserver = Bloc.observer;
    Bloc.observer = observer;

    when(() => settingsCubit.state)
        .thenReturn(const ButterflySettings(defaultTemplate: 'default'));
    when(() => settingsCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => settingsCubit.getRemote(any())).thenReturn(null);
    when(() => settingsCubit.addRecentHistory(any())).thenAnswer((_) async {});
  });

  tearDown(() async {
    Bloc.observer = previousObserver;
    router.dispose();
    await windowCubit.close();
  });

  Future<void> pumpUntil(
    WidgetTester tester,
    bool Function() condition,
    String description,
  ) async {
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1)),
      );
      if (condition()) return;
    }
    final exception = tester.takeException();
    fail(
      'Timed out waiting for $description '
      '(ProjectPage: ${find.byType(ProjectPage).evaluate().length}, '
      'all ProjectPage: '
      '${find.byType(ProjectPage, skipOffstage: false).evaluate().length}, '
      'Progress: ${find.byType(CircularProgressIndicator).evaluate().length}, '
      'Scaffold: ${find.byType(Scaffold).evaluate().length}, '
      'DocumentBloc create/close: '
      '${observer.documentBlocCreates}/${observer.documentBlocCloses}, '
      'events: ${observer.events}, '
      'exception: $exception)',
    );
  }

  Widget buildApp({
    SettingsCubit? preferences,
    NoteData? embedDocument,
    String embedFileName = '',
    EmbedFullScreen embedFullScreen = EmbedFullScreen.enabled,
    Object? importData,
    bool readLocalFile = false,
    bool guardDocumentExit = false,
  }) {
    final document =
        embedDocument ??
        DocumentDefaults.createDocument(
          name: 'Lifecycle test',
          page: const DocumentPage(backgrounds: []),
        );
    fileSystem.buildTemplateSystem().updateFile('default', document);
    router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Center(
              child: TextButton(
                key: const ValueKey('open-document'),
                onPressed: () => openFile(
                  context,
                  true,
                  AssetLocation.local('lifecycle.bfly'),
                  document,
                ),
                child: const Text('Open'),
              ),
            ),
          ),
          routes: [
            GoRoute(
              name: 'local',
              path: 'local/:path(.*)',
              onExit: guardDocumentExit ? ProjectPage.onExit : null,
              builder: (context, state) {
                final path = state.pathParameters['path'] ?? '';
                return ProjectPage(
                  data: readLocalFile ? null : state.extra ?? document,
                  location: AssetLocation.local(path),
                );
              },
            ),
            GoRoute(
              name: 'new',
              path: 'new',
              builder: (context, state) => ProjectPage(
                data: state.extra ?? document,
                isNewDocument: true,
                initialDirectory: state.uri.queryParameters['directory'],
                location: AssetLocation.local(
                  state.uri.queryParameters['path'] ?? '',
                ),
              ),
            ),
            GoRoute(
              path: 'import',
              builder: (context, state) =>
                  ProjectPage(data: importData ?? document),
            ),
            GoRoute(
              name: 'native',
              path: 'native',
              builder: (context, state) => ProjectPage(
                location: AssetLocation.local(
                  state.uri.queryParameters['path']!,
                ),
                absolute: true,
              ),
            ),
            GoRoute(
              path: 'embed',
              builder: (context, state) => ProjectPage(
                data: state.extra ?? document.toFile(),
                embedding: Embedding(
                  internal: true,
                  fileName: embedFileName,
                  fullScreen: embedFullScreen,
                ),
              ),
            ),
          ],
        ),
      ],
    );

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ButterflyFileSystem>.value(value: fileSystem),
        RepositoryProvider<FontService>(
          create: (context) => FontService(fileSystem),
        ),
        RepositoryProvider<ClipboardManager>.value(
          value: UnsupportedClipboardManager(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<SettingsCubit>.value(
            value: preferences ?? settingsCubit,
          ),
          BlocProvider<WindowCubit>.value(value: windowCubit),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: const [
            ...AppLocalizations.localizationsDelegates,
            LeapLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
  }

  Future<EditorController> openEditor(
    WidgetTester tester, {
    NoteData? document,
    SettingsCubit? preferences,
  }) async {
    await tester.pumpWidget(
      buildApp(embedDocument: document, preferences: preferences),
    );
    await tester.tap(find.byKey(const ValueKey('open-document')));
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'document open',
    );
    await tester.pumpAndSettle();
    return observer.lastDocumentBloc!.editorController;
  }

  Future<SettingsCubit> loadCalibrationSettings({
    bool experimental = true,
  }) async {
    final cubit = SettingsCubit(await SharedPreferences.getInstance());
    addTearDown(cubit.close);
    if (experimental) await cubit.addFlag('calibratedZoom');
    return cubit;
  }

  Future<void> pressControlKey(
    WidgetTester tester,
    LogicalKeyboardKey key,
  ) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
  }

  testWidgets('Add tool finds the combined spacer caption and type', (
    tester,
  ) async {
    await openEditor(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ObjectKey('add-button')),
      200,
      scrollable: find.descendant(
        of: find.byType(EditToolbar),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.byTooltip('Add'));
    await pumpUntil(
      tester,
      () => find.widgetWithText(BoxTile, 'Import').evaluate().isNotEmpty,
      'Add dialog presets',
    );
    await tester.pumpAndSettle();
    final search = find.descendant(
      of: find.byType(AddDialog),
      matching: find.byType(SearchBar),
    );
    await tester.enterText(search, 'Horizontal Spacer');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(BoxTile, 'Horizontal'), findsWidgets);
  });

  testWidgets('floating editor flag updates the canvas layout live', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1262, 711);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var settings = const ButterflySettings(defaultTemplate: 'default');
    final changes = StreamController<ButterflySettings>.broadcast();
    addTearDown(changes.close);
    when(() => settingsCubit.state).thenAnswer((_) => settings);
    when(() => settingsCubit.stream).thenAnswer((_) => changes.stream);

    await openEditor(tester);
    final bloc = observer.lastDocumentBloc;
    expect(tester.widget<PadAppBar>(find.byType(PadAppBar)).floating, isFalse);
    expect(tester.getTopLeft(find.byType(MainViewViewport)).dy, greaterThan(0));
    expect(find.byType(NavigationRail), findsOneWidget);

    settings = settings.copyWith(flags: ['floatingEditor']);
    changes.add(settings);
    await tester.pumpAndSettle();

    expect(tester.widget<PadAppBar>(find.byType(PadAppBar)).floating, isTrue);
    expect(
      tester.getRect(find.byType(MainViewViewport)),
      const Rect.fromLTWH(0, 0, 1262, 711),
    );
    expect(find.byType(NavigationRail), findsNothing);
    settings = settings.copyWith(flags: []);
    changes.add(settings);
    await tester.pumpAndSettle();
    expect(tester.widget<PadAppBar>(find.byType(PadAppBar)).floating, isFalse);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(observer.lastDocumentBloc, same(bloc));
    expect(tester.takeException(), isNull);
  });

  testWidgets('floating editor adapts to compact screens and hidden UI', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        flags: ['floatingEditor'],
      ),
    );
    final editor = await openEditor(tester);
    expect(tester.widget<PadAppBar>(find.byType(PadAppBar)).floating, isTrue);

    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpAndSettle();
    expect(tester.widget<PadAppBar>(find.byType(PadAppBar)).floating, isFalse);
    expect(tester.getTopLeft(find.byType(MainViewViewport)).dy, greaterThan(0));
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(1200, 800);
    await tester.pumpAndSettle();
    editor.inputCubit.toggleKeyboardHideUI();
    await tester.pumpAndSettle();
    expect(find.byType(PadAppBar), findsNothing);
    expect(find.byType(NavigatorView), findsNothing);
    expect(find.byType(Card).hitTestable(), findsNothing);

    editor.inputCubit.exitHideUI();
    await tester.pumpAndSettle();
    expect(tester.widget<PadAppBar>(find.byType(PadAppBar)).floating, isTrue);
    await windowCubit.changeFullScreen(true);
    await tester.pumpAndSettle();
    expect(find.byType(PadAppBar), findsNothing);
    expect(find.byType(NavigatorView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('floating logo ripple matches the rounded card', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        flags: ['floatingEditor'],
      ),
    );
    await openEditor(tester);

    final menu = find.descendant(
      of: find.byType(PadAppBar),
      matching: find.byType(MainPopupMenu),
    );
    final card = find.ancestor(of: menu, matching: find.byType(Card));
    final ink = find.descendant(of: menu, matching: find.byType(InkWell));
    expect(tester.widget<Card>(card).shape, isA<RoundedRectangleBorder>());
    expect(
      tester.widget<InkWell>(ink).customBorder,
      tester.widget<Card>(card).shape,
    );
    expect(tester.getRect(ink), tester.getRect(card));
  });

  testWidgets('floating Butterfly menu opens the change-folder dialog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        flags: ['floatingEditor'],
      ),
    );
    final document = DocumentDefaults.createDocument(name: 'Move test');
    await fileSystem.buildDocumentSystem().updateFile(
      'lifecycle.bfly',
      document.toFile(),
    );
    await openEditor(tester, document: document);

    const label = 'Change document path';
    expect(find.byTooltip(label), findsNothing);
    await tester.tap(find.byTooltip('Actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, label));
    final dialog = find.byType(FileSystemAssetMoveDialog);
    await pumpUntil(tester, () => dialog.evaluate().isNotEmpty, 'move dialog');
    expect(
      tester.widget<FileSystemAssetMoveDialog>(dialog).assets.single.fileName,
      'lifecycle.bfly',
    );
  });

  for (final (side, edge) in [
    (NavigatorPosition.left, OptionsPanelPosition.top),
    (NavigatorPosition.right, OptionsPanelPosition.bottom),
  ]) {
    testWidgets('floating navigator leaves ${edge.name} toolbars in place', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1262, 711);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final top = edge == OptionsPanelPosition.top;
      when(() => settingsCubit.state).thenReturn(
        ButterflySettings(
          defaultTemplate: 'default',
          flags: const ['floatingEditor'],
          navigatorPosition: side,
          optionsPanelPosition: edge,
          toolbarPosition: top ? ToolbarPosition.top : ToolbarPosition.bottom,
        ),
      );
      await openEditor(tester);
      await tester.tap(find.byTooltip('Pen').hitTestable());
      final paletteContents = find.descendant(
        of: find.byType(ColorToolbarView),
        matching: find.byType(ListView),
      );
      await pumpUntil(
        tester,
        () => paletteContents.evaluate().isNotEmpty,
        'palette contents',
      );
      await tester.pumpAndSettle();

      final palette = find.byType(ColorToolbarView);
      final toolbar = find.descendant(
        of: find.byType(EditToolbar),
        matching: find.byType(Card),
      );
      final viewport = find.byType(MainViewViewport);
      final paletteRect = tester.getRect(palette);
      final toolbarRect = tester.getRect(toolbar);
      final canvasRect = tester.getRect(viewport);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigatorView),
          matching: find.byTooltip('Pages'),
        ),
      );
      await tester.pumpAndSettle();
      final navigatorRect = tester.getRect(find.byType(DocumentNavigator));
      expect(tester.getRect(palette), paletteRect);
      expect(tester.getRect(toolbar), toolbarRect);
      expect(tester.getRect(viewport), canvasRect);
      if (top) {
        expect(
          navigatorRect.top,
          greaterThanOrEqualTo(max(paletteRect.bottom, toolbarRect.bottom)),
        );
      } else {
        expect(
          navigatorRect.bottom,
          lessThanOrEqualTo(min(paletteRect.top, toolbarRect.top)),
        );
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('floating header aligns without stretching the options toolbar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1262, 711);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        flags: ['floatingEditor'],
        nativeTitleBar: true,
      ),
    );
    await openEditor(tester);
    await tester.tap(find.byTooltip('Pen').hitTestable());
    await tester.pumpAndSettle();

    final header = find.byType(PadAppBar);
    final actions = find.ancestor(
      of: find.descendant(of: header, matching: find.byType(MainPopupMenu)),
      matching: find.byType(Card),
    );
    final title = find.ancestor(
      of: find.descendant(of: header, matching: find.byType(TextFormField)),
      matching: find.byType(Card),
    );
    final tools = find.descendant(
      of: find.byType(EditToolbar),
      matching: find.byType(Card),
    );
    final options = find.descendant(
      of: find.byType(ToolbarView),
      matching: find.byType(Card),
    );
    final navigator = find.descendant(
      of: find.byType(NavigatorView),
      matching: find.byType(Card),
    );

    final actionsRect = tester.getRect(actions);
    final headerRect = tester.getRect(header);
    final shape = tester.widget<Card>(title).shape;
    expect(actionsRect.height, lessThan(72));
    for (final card in [title, tools]) {
      final rect = tester.getRect(card);
      expect(rect.top, actionsRect.top);
      expect(rect.height, actionsRect.height);
    }
    for (final card in [title, tools, options, navigator]) {
      expect(tester.widget<Card>(card).shape, shape);
    }
    final optionsSurface = find
        .descendant(of: options, matching: find.byType(Material))
        .first;
    final palette = tester.widget<ColorToolbarView>(
      find.byType(ColorToolbarView),
    );
    final paletteRect = tester.getRect(optionsSurface);
    expect(paletteRect.height, palette.preferredSize.height);
    expect(paletteRect.height, lessThan(actionsRect.height));
    expect(paletteRect.top - actionsRect.bottom, lessThan(8));
    final edgeInset = actionsRect.left - headerRect.left;
    expect(edgeInset, greaterThan(0));
    expect(edgeInset, lessThan(8));
    expect(headerRect.right - tester.getRect(tools).right, edgeInset);
    Finder toolbarButton(String text) =>
        find.descendant(of: tools, matching: find.byTooltip(text));
    final pen = toolbarButton('Pen');
    final toolRect = tester.getRect(pen);
    final toolsRect = tester.getRect(tools);
    expect(toolRect.height, lessThan(toolsRect.height));
    expect(toolRect.center.dy, toolsRect.center.dy);
    final selectedFill = find.descendant(of: pen, matching: find.byType(Ink));
    expect(
      tester.widget<Ink>(selectedFill).decoration,
      isA<BoxDecoration>().having(
        (decoration) => decoration.color,
        'fill color',
        ColorScheme.of(tester.element(pen)).primaryContainer,
      ),
    );
    await tester.tap(toolbarButton('Add'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(find.byType(AddDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('floating title keeps its theme fill without an idle underline', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        flags: ['floatingEditor'],
        autosave: false,
      ),
    );
    await openEditor(tester);

    final title = find.descendant(
      of: find.byType(PadAppBar),
      matching: find.byType(TextField),
    );
    final decoration = tester.widget<TextField>(title).decoration!;
    expect(decoration.filled, isTrue);
    expect(decoration.isDense, isNot(true));
    expect(
      decoration.enabledBorder,
      isA<UnderlineInputBorder>().having(
        (border) => border.borderSide,
        'stroke',
        BorderSide.none,
      ),
    );
    expect(decoration.fillColor, isNull);
    expect(decoration.focusedBorder, isNull);
    expect(tester.getSize(title).height, greaterThanOrEqualTo(48));
    expect(
      find.descendant(of: title, matching: find.byTooltip('Rename')),
      findsNothing,
    );
    await tester.enterText(title, 'Renamed note');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpUntil(
      tester,
      () =>
          (observer.lastDocumentBloc!.state as DocumentLoadSuccess)
              .metadata
              .name ==
          'Renamed note',
      'floating title rename',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'floating editor close button covers the top-right screen corner',
    (tester) async {
      tester.view.physicalSize = const Size(1262, 711);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      when(() => settingsCubit.state).thenReturn(
        const ButterflySettings(
          defaultTemplate: 'default',
          flags: ['floatingEditor'],
        ),
      );
      await openEditor(tester);
      final controls = find.byType(
        WindowButtons<SettingsCubit, ButterflySettings>,
      );
      final surface = find.ancestor(
        of: controls,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Material && widget.shape is RoundedRectangleBorder,
        ),
      );
      final shape =
          tester.widget<Material>(surface).shape! as RoundedRectangleBorder;
      final radius = shape.borderRadius.resolve(TextDirection.ltr);
      expect(radius.bottomLeft, isNot(Radius.zero));
      expect(radius.topRight, Radius.zero);
      final closeButton = find
          .byWidgetPredicate(
            (widget) => widget is IconButton && widget.tooltip == 'Close',
          )
          .hitTestable();
      expect(closeButton, findsOneWidget);
      expect(
        tester
            .hitTestOnBinding(const Offset(1261.5, 0.5))
            .path
            .map((entry) => entry.target),
        contains(tester.renderObject(closeButton)),
      );
    },
  );

  testWidgets(
    'floating search handles literal queries and opens matches on their page',
    (tester) async {
      tester.view.physicalSize = const Size(1262, 711);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      when(() => settingsCubit.state).thenReturn(
        const ButterflySettings(
          defaultTemplate: 'default',
          autosave: false,
          flags: ['floatingEditor'],
        ),
      );
      const waypoint = Waypoint('Plan [draft]', Point(300, 450), 1.75);
      final (document, targetPage) = DocumentDefaults.createDocument(
        name: 'Search test',
        page: const DocumentPage(backgrounds: []),
      ).setPage(const DocumentPage(waypoints: [waypoint]), 'Research');
      final editor = await openEditor(tester, document: document);
      final controller = tester
          .widget<PadAppBar>(find.byType(PadAppBar))
          .searchController;
      await tester.tap(find.byTooltip('Search').hitTestable());
      await tester.pumpAndSettle();
      controller.text = 'no such result';
      await pumpUntil(
        tester,
        () => find.text('No results found').evaluate().isNotEmpty,
        'empty search results',
      );
      controller.text = '[';
      await pumpUntil(
        tester,
        () => find.text('Plan [draft]').evaluate().isNotEmpty,
        'literal query match',
      );
      expect(find.text('Waypoint · Research'), findsOneWidget);
      tester.widget<SearchBar>(find.byType(SearchBar)).onSubmitted!('[');
      await pumpUntil(
        tester,
        () =>
            observer.lastDocumentBloc!.state is DocumentLoadSuccess &&
            (observer.lastDocumentBloc!.state as DocumentLoadSuccess)
                    .pageName ==
                targetPage &&
            editor.transformCubit.state.position == const Offset(300, 450),
        'search result navigation',
      );
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);
      expect(editor.transformCubit.state.size, 1.75);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'floating header keeps large text within its height and hides native controls',
    (tester) async {
      tester.view.physicalSize = const Size(1262, 711);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      when(() => settingsCubit.state).thenReturn(
        const ButterflySettings(
          defaultTemplate: 'default',
          flags: ['floatingEditor'],
          nativeTitleBar: true,
          cameraControlsVisibility: CameraControlsVisibility.hidden,
          toolbarSize: ToolbarSize.tiny,
        ),
      );
      await openEditor(tester);
      expect(
        find.byType(WindowButtons<SettingsCubit, ButterflySettings>),
        findsNothing,
      );
      final headerRect = tester.getRect(find.byType(PadAppBar));
      final titleRect = tester.getRect(find.byType(TextFormField));
      expect(headerRect.contains(titleRect.topLeft), isTrue);
      expect(headerRect.contains(titleRect.bottomRight), isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('undo and redo survive touch Hand mapping and lost focus', (
    tester,
  ) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        autosave: false,
        inputConfiguration: InputConfiguration(
          touch: InputMapping(InputMapping.handToolValue),
        ),
      ),
    );
    final editor = await openEditor(tester);
    final bloc = observer.lastDocumentBloc!;
    final original = (bloc.state as DocumentLoadSuccess).metadata.description;
    bloc.add(const DocumentDescriptionChanged(description: 'Edited note'));
    await pumpUntil(
      tester,
      () =>
          (bloc.state as DocumentLoadSuccess).metadata.description ==
          'Edited note',
      'document edit',
    );
    final drag = await tester.startGesture(
      tester.getCenter(find.byType(MainViewViewport)),
      kind: PointerDeviceKind.touch,
    );
    await drag.moveBy(const Offset(60, 30));
    await drag.up();
    await tester.pumpAndSettle();

    // A control or canvas tap can leave the route's focus scope focused.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(editor.focusNode.hasFocus, isFalse);
    await pressControlKey(tester, LogicalKeyboardKey.keyZ);
    expect((bloc.state as DocumentLoadSuccess).metadata.description, original);
    await pressControlKey(tester, LogicalKeyboardKey.keyY);
    expect(
      (bloc.state as DocumentLoadSuccess).metadata.description,
      'Edited note',
    );
    router.go('/');
    await pumpUntil(
      tester,
      () => observer.documentBlocCloses == 1,
      'document close',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('document shortcuts yield to text fields and modal dialogs', (
    tester,
  ) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(defaultTemplate: 'default', autosave: false),
    );
    final editor = await openEditor(tester);
    final bloc = observer.lastDocumentBloc!;
    bloc.add(const DocumentDescriptionChanged(description: 'Edited note'));
    await pumpUntil(
      tester,
      () =>
          (bloc.state as DocumentLoadSuccess).metadata.description ==
          'Edited note',
      'document edit',
    );
    final titleField = find.byWidgetPredicate(
      (widget) =>
          widget is TextFormField &&
          widget.controller?.text == 'Lifecycle test',
    );
    await tester.tap(titleField);
    await tester.pumpAndSettle();
    expect(editor.isEditingText, isTrue);
    await pressControlKey(tester, LogicalKeyboardKey.keyZ);
    expect(
      (bloc.state as DocumentLoadSuccess).metadata.description,
      'Edited note',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    final context = tester.element(find.byType(MainViewViewport));
    final dialog = showDialog<void>(
      context: context,
      builder: (context) => const AlertDialog(content: Text('Dialog')),
    );
    await tester.pumpAndSettle();
    await pressControlKey(tester, LogicalKeyboardKey.keyZ);
    expect(
      (bloc.state as DocumentLoadSuccess).metadata.description,
      'Edited note',
    );
    Navigator.of(context).pop();
    await dialog;
    await tester.pumpAndSettle();
    await pressControlKey(tester, LogicalKeyboardKey.keyZ);
    expect((bloc.state as DocumentLoadSuccess).metadata.description, isEmpty);
    router.go('/');
    await pumpUntil(
      tester,
      () => observer.documentBlocCloses == 1,
      'document close',
    );
    await pressControlKey(tester, LogicalKeyboardKey.keyY);
    expect(tester.takeException(), isNull);
  });

  for (final visibility in SimpleToolbarVisibility.values) {
    testWidgets('simple toolbar $visibility visibility follows drawing', (
      tester,
    ) async {
      when(() => settingsCubit.state).thenReturn(
        ButterflySettings(
          defaultTemplate: 'default',
          autosave: false,
          simpleToolbarVisibility: visibility,
        ),
      );
      final editor = await openEditor(tester);
      final bloc = observer.lastDocumentBloc!;
      await editor.toolCubit.changeTool(
        editor,
        bloc,
        index: 1,
        allowBake: false,
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(ColorToolbarView),
        visibility == SimpleToolbarVisibility.hide ? findsNothing : findsOne,
      );
      final stroke = await tester.startGesture(
        tester.getCenter(find.byType(MainViewViewport)),
        kind: PointerDeviceKind.mouse,
      );
      await stroke.moveBy(const Offset(50, 30));
      await tester.pumpAndSettle();
      expect(
        find.byType(ColorToolbarView),
        visibility == SimpleToolbarVisibility.show ? findsOne : findsNothing,
      );
      await stroke.up();
      await tester.pumpAndSettle();
      expect(
        find.byType(ColorToolbarView),
        visibility == SimpleToolbarVisibility.show ? findsOne : findsNothing,
      );

      await editor.toolCubit.changeTool(
        editor,
        bloc,
        index: 1,
        allowBake: false,
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(ColorToolbarView),
        visibility == SimpleToolbarVisibility.hide ? findsNothing : findsOne,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('any handler can reserve keyboard input for text editing', (
    tester,
  ) async {
    final editor = await openEditor(tester);
    final handler = _TextInputHandler();
    await editor.toolCubit.changeTool(
      editor,
      observer.lastDocumentBloc!,
      handler: handler,
      allowBake: false,
    );
    await tester.pumpAndSettle();
    editor.focusNode.requestFocus();
    await tester.pump();

    // Changing input ownership must take effect without rebuilding shortcuts.
    handler.editing = true;
    expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.space), isFalse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.space), isFalse);
    final center = tester.getCenter(find.byType(MainViewViewport));
    final drag = await tester.startGesture(
      center + const Offset(100, 0),
      kind: PointerDeviceKind.mouse,
    );
    await drag.moveTo(center + const Offset(0, 100));
    await drag.up();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(editor.transformCubit.state.rotation, 0);

    handler.editing = false;
    expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.space), isTrue);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    expect(tester.takeException(), isNull);
  });

  for (final mode in LabelMode.values) {
    testWidgets('label $mode uses live document history and autosave', (
      tester,
    ) async {
      // A custom Redo binding takes precedence over right alignment.
      final redoKey = mode == LabelMode.text
          ? LogicalKeyboardKey.keyR
          : LogicalKeyboardKey.keyY;
      if (mode == LabelMode.text) {
        await tester.runAsync(
          () => keybinder.updateBinding(
            redoShortcut.id,
            SingleActivator(redoKey, control: true),
          ),
        );
        addTearDown(() => keybinder.resetBinding(redoShortcut.id));
      }
      when(() => settingsCubit.state).thenReturn(
        const ButterflySettings(
          defaultTemplate: 'default',
          delayedAutosave: false,
        ),
      );
      final document =
          DocumentDefaults.createDocument(
            name: 'Live labels',
            page: DocumentPage(
              layers: [
                DocumentLayer(
                  id: '',
                  content: [
                    PenElement(
                      id: 'existing',
                      points: [PathPoint(20, 20), PathPoint(50, 50)],
                    ),
                  ],
                ),
              ],
            ),
          ).setInfo(
            DocumentInfo(
              tools: [
                LabelTool(id: 'label', mode: mode),
                HandTool(id: 'hand'),
              ],
            ),
          );
      final editor = await openEditor(tester, document: document);
      final bloc = observer.lastDocumentBloc!;
      String? documentText(DocumentPage? page) =>
          page?.content.whereType<LabelElement>().singleOrNull?.text;
      String? liveText() =>
          documentText((bloc.state as DocumentLoadSuccess).page);
      await tester.pumpAndSettle();
      final viewport = find.byType(MainViewViewport);
      final center = tester.getCenter(viewport);
      await tester.tapAt(center);
      final label = editor.toolCubit.getHandler() as LabelHandler;
      await pumpUntil(
        tester,
        () => label.isCurrentlyEditing && tester.testTextInput.hasAnyClients,
        'label text input',
      );
      await tester.pumpAndSettle();
      expect(label.isCurrentlyEditing, isTrue);
      expect(tester.testTextInput.hasAnyClients, isTrue);
      tester.testTextInput.enterText('hello');
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      final cachedImage = editor.rendererCubit.state.cameraViewport.image;
      expect(cachedImage, isNotNull);

      // Flutter only sends text input after an unhandled hardware key.
      final handled = await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      expect(handled, isFalse);
      tester.testTextInput.enterText('hello ');
      await tester.pumpAndSettle();
      expect(
        editor.rendererCubit.state.cameraViewport.image,
        same(cachedImage),
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      final shiftHandled = await tester.sendKeyDownEvent(
        LogicalKeyboardKey.space,
      );
      expect(shiftHandled, isFalse);
      tester.testTextInput.enterText('hello  world');
      await tester.pumpAndSettle();

      // Selecting label text while holding Shift+Space must not rotate.
      final drag = await tester.startGesture(
        center + const Offset(100, 0),
        kind: PointerDeviceKind.mouse,
      );
      await drag.moveTo(center + const Offset(0, 100));
      await drag.up();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.rotation, 0);
      expect(label.currentTextEditingValue.text, 'hello  world');
      expect(liveText(), 'hello  world');
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      final caret = editor.toolCubit.state.foregrounds
          .whereType<LabelSelectionCursor>()
          .single
          .element
          .selection;
      expect(caret, const TextSelection.collapsed(offset: 11));
      await pressControlKey(tester, LogicalKeyboardKey.keyA);
      final selection = editor.toolCubit.state.foregrounds
          .whereType<LabelSelectionCursor>()
          .single
          .element
          .selection;
      expect(selection.start, 0);
      expect(selection.end, 12);
      await pumpUntil(
        tester,
        () => editor.saveCubit.state.saved == SaveState.saved,
        'autosave while the label is still editing',
      );
      final saved = await fileSystem.buildDocumentSystem().getAsset(
        editor.saveCubit.state.location.path,
      );
      final note = (saved as FileSystemFile<NoteFile>).data!.load()!;
      expect(
        documentText(note.getPage(note.getPages(true).first)),
        'hello  world',
      );

      expect(bloc.canSendUndo, isTrue);
      await pressControlKey(tester, LogicalKeyboardKey.keyZ);
      expect(label.currentTextEditingValue.text, 'hello ');
      expect(liveText(), 'hello ');
      expect(bloc.canSendRedo, isTrue);
      await pressControlKey(tester, redoKey);
      expect(label.currentTextEditingValue.text, 'hello  world');
      expect(liveText(), 'hello  world');

      // Undo a queued input update before the document event has run.
      tester.testTextInput.enterText('hello  world!');
      bloc.sendUndo();
      await tester.pumpAndSettle();
      expect(liveText(), 'hello  world');
      expect(label.currentTextEditingValue.text, 'hello  world');

      tester.testTextInput.enterText('');
      await tester.pumpAndSettle();
      expect(liveText(), isNull);
      await pressControlKey(tester, LogicalKeyboardKey.keyZ);
      expect(label.currentTextEditingValue.text, 'hello  world');
      expect(liveText(), 'hello  world');

      // Leaving the editor restores canvas shortcuts without a history entry.
      await editor.toolCubit.changeTool(
        editor,
        bloc,
        index: 1,
        allowBake: false,
      );
      await tester.pumpAndSettle();
      expect(tester.testTextInput.hasAnyClients, isFalse);
      expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.space), isTrue);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      final element = (bloc.state as DocumentLoadSuccess).page.content
          .whereType<LabelElement>()
          .single;
      expect(switch (element) {
        TextElement e => e.area.paragraph.text,
        MarkdownElement e => e.text,
        _ => null,
      }, 'hello  world');
      await pressControlKey(tester, LogicalKeyboardKey.keyZ);
      expect(liveText(), 'hello ');
      await pressControlKey(tester, redoKey);
      expect(liveText(), 'hello  world');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      await tester.runAsync(
        () => editor.toolCubit.changeTool(
          editor,
          bloc,
          index: 0,
          allowBake: false,
        ),
      );
      await tester.pumpAndSettle();
      final bounds = editor.rendererCubit.renderers
          .firstWhere((renderer) => renderer.element is LabelElement)
          .rect!;
      final click =
          tester.getTopLeft(viewport) +
          editor.transformCubit.state.globalToLocal(
            Offset(bounds.right - 1, bounds.center.dy),
          );
      expect(tester.getRect(viewport).contains(click), isTrue);
      await tester.tapAt(click, kind: PointerDeviceKind.mouse);
      final reopened = editor.toolCubit.getHandler() as LabelHandler;
      await pumpUntil(tester, () => reopened.isEditingText, 'label reopen');
      expect(reopened.currentTextEditingValue.selection.extentOffset, 12);
      await tester.pump(const Duration(seconds: 4));
      expect(tester.takeException(), isNull);
    });
  }

  Finder cameraButton(String tooltip) => find.descendant(
    of: find.byType(ZoomView),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is IconButton &&
          (widget.tooltip == tooltip ||
              (widget.icon is Tooltip &&
                  (widget.icon as Tooltip).message == tooltip)),
    ),
  );

  Finder cameraField(String label) => find.descendant(
    of: find.byKey(
      ValueKey(label == 'Zoom' ? 'camera-zoom' : 'camera-rotation'),
    ),
    matching: find.byType(TextField),
  );

  Future<void> openCamera(WidgetTester tester, EditorController editor) async {
    editor.toolCubit.changeSelection(editor);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Camera'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Camera'));
    await tester.pumpAndSettle();
  }

  Finder cameraZoomSlider() => find.descendant(
    of: find.byWidgetPredicate(
      (widget) =>
          widget is ExactSlider &&
          widget.header is Text &&
          (widget.header as Text).data == 'Zoom',
    ),
    matching: find.byType(Slider),
  );

  for (final controls in [
    ZoomPanelControls.sliderAndButtons,
    ZoomPanelControls.buttons,
    ZoomPanelControls.none,
  ]) {
    testWidgets('mobile camera layout ${controls.name} shows chosen controls', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      when(() => settingsCubit.state).thenReturn(
        ButterflySettings(
          defaultTemplate: 'default',
          zoomPanelControls: controls,
          rotationDisplay: RotationDisplay.always,
        ),
      );
      final editor = await openEditor(tester);
      editor.inputCubit.detectPen(true);
      await tester.pumpAndSettle();
      expect(cameraField('Zoom'), findsNothing);
      expect(cameraField('Rotation'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ZoomView),
          matching: find.byType(Slider),
        ),
        controls == ZoomPanelControls.sliderAndButtons
            ? findsNWidgets(2)
            : findsNothing,
      );
      expect(
        cameraButton('Zoom in'),
        controls.showButtons ? findsOneWidget : findsNothing,
      );
      expect(
        cameraButton('Rotate left'),
        controls.showButtons ? findsOneWidget : findsNothing,
      );
      expect(cameraButton('Reset zoom'), findsOneWidget);
      expect(cameraButton('Reset rotation'), findsOneWidget);
      if (!controls.showSlider) {
        expect(
          tester.getSize(find.byKey(const ValueKey('camera-zoom'))).width,
          controls == ZoomPanelControls.none ? lessThan(40) : lessThan(112),
        );
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('buttons-only camera controls step, clamp and reset', (
    tester,
  ) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        zoomPanelControls: ZoomPanelControls.buttons,
        rotationDisplay: RotationDisplay.always,
        zoomStep: .1,
        rotationStep: 15,
      ),
    );
    final editor = await openEditor(tester);
    await tester.tap(cameraButton('Zoom in'));
    await tester.pumpAndSettle();
    expect(editor.transformCubit.state.size, closeTo(1.1, 1e-9));
    await tester.tap(cameraButton('Zoom out'));
    await tester.pumpAndSettle();
    expect(editor.transformCubit.state.size, closeTo(1, 1e-9));
    await tester.tap(cameraButton('Rotate right'));
    await tester.pumpAndSettle();
    expect(editor.transformCubit.state.rotation, closeTo(pi / 12, 1e-9));
    await tester.tap(cameraButton('Rotate left'));
    await tester.pumpAndSettle();
    expect(editor.transformCubit.state.rotation, closeTo(0, 1e-9));
    editor.transformCubit.size(10);
    editor.transformCubit.rotate(pi);
    await tester.pumpAndSettle();
    expect(
      tester.widget<IconButton>(cameraButton('Zoom in')).onPressed,
      isNull,
    );
    expect(
      tester.widget<IconButton>(cameraButton('Rotate left')).onPressed,
      isNull,
    );
    await tester.tap(cameraButton('Reset zoom'));
    await tester.tap(cameraButton('Reset rotation'));
    await tester.pumpAndSettle();
    expect(editor.transformCubit.state.size, 1);
    expect(editor.transformCubit.state.rotation, 0);
    editor.transformCubit.size(.1);
    await tester.pumpAndSettle();
    expect(
      tester.widget<IconButton>(cameraButton('Zoom out')).onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  Future<void> wheel(WidgetTester tester, double distance) =>
      tester.sendEventToBinding(
        PointerScrollEvent(
          kind: PointerDeviceKind.mouse,
          position:
              tester.getCenter(find.byType(MainViewViewport)) +
              const Offset(60, 35),
          scrollDelta: Offset(0, distance),
        ),
      );

  testWidgets('smooth wheel zoom overlaps steps and anchors the cursor', (
    tester,
  ) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        flags: ['smoothNavigation', 'infiniteZoom'],
      ),
    );
    final camera = (await openEditor(tester)).transformCubit;
    final cursor =
        tester.getSize(find.byType(MainViewViewport)).center(Offset.zero) +
        const Offset(60, 35);
    camera.teleport(const Offset(20, 40), 1e6, pi / 6);
    final anchor = camera.state.localToGlobal(cursor);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await wheel(tester, -100);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(camera.state.size, inExclusiveRange(1.05e6, 1e6 * exp(.5)));
    await wheel(tester, -100);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(camera.state.size, closeTo(1e6 * e, .001));
    expect(
      (camera.state.globalToLocal(anchor) - cursor).distance,
      lessThan(.001),
    );
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('smooth wheel pans and stops as soon as drawing starts', (
    tester,
  ) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        flags: ['smoothNavigation'],
      ),
    );
    final camera = (await openEditor(tester)).transformCubit;
    final start = camera.state.position;
    await wheel(tester, 100);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(camera.state.position.dy - start.dy, inExclusiveRange(10, 30));
    await tester.pumpAndSettle();
    expect(camera.state.position.dy - start.dy, closeTo(100, 1e-6));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await wheel(tester, 80);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final stopped = camera.state;
    expect(stopped.position.dx - start.dx, inExclusiveRange(0, 80));
    final pointer = await tester.startGesture(
      tester.getCenter(find.byType(MainViewViewport)),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(camera.state, stopped);
    await pointer.up();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('wheel stays immediate without smooth navigation', (
    tester,
  ) async {
    final camera = (await openEditor(tester)).transformCubit;
    final start = camera.state;
    await wheel(tester, 80);
    expect(camera.state.position, start.position + const Offset(0, 80));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await wheel(tester, -100);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(camera.state.size, 1.5);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('infinite zoom keeps new pen strokes the same width on screen', (
    tester,
  ) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        flags: ['infiniteZoom'],
      ),
    );
    final editor = await openEditor(tester);
    final bloc = observer.lastDocumentBloc!;
    await editor.toolCubit.changeTool(editor, bloc, index: 1, allowBake: false);
    await tester.pumpAndSettle();
    final viewport = find.byType(MainViewViewport);
    final center = tester.getCenter(viewport);
    final cursor = tester.getSize(viewport).center(Offset.zero);
    const zooms = [1.0, kMaxInfiniteZoom, kMinInfiniteZoom];
    for (final zoom in zooms) {
      editor.transformCubit.size(zoom, cursor);
      await tester.pumpAndSettle();
      final stroke = await tester.startGesture(
        center,
        kind: PointerDeviceKind.mouse,
      );
      await stroke.moveBy(const Offset(50, 30));
      await stroke.up();
      await tester.pumpAndSettle();
    }
    final strokes = (bloc.state as DocumentLoadSuccess).page.content
        .whereType<PenElement>();
    expect(strokes.map((e) => e.zoom), zooms);
    for (final stroke in strokes) {
      expect(
        stroke.property.strokeWidth * stroke.zoom!,
        closeTo(strokes.first.property.strokeWidth, 1e-6),
      );
      expect(
        (stroke.points.last.x - stroke.points.first.x) * stroke.zoom!,
        closeTo(50, stroke.zoom == kMaxInfiniteZoom ? .1 : .001),
      );
    }
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('infinite zoom keeps the slider, input and shortcuts in sync', (
    tester,
  ) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        flags: ['infiniteZoom'],
        zoomStep: .1,
      ),
    );
    final camera = (await openEditor(tester)).transformCubit;
    final slider = tester.widget<Slider>(
      find.descendant(
        of: find.byKey(const ValueKey('camera-zoom')),
        matching: find.byType(Slider),
      ),
    );
    slider.onChanged!((slider.min + slider.max) / 2);
    await tester.pumpAndSettle();
    expect(
      camera.state.size,
      closeTo(sqrt(kMinInfiniteZoom * kMaxInfiniteZoom), 1e-6),
    );
    slider.onChanged!(slider.min);
    await tester.pumpAndSettle();
    expect(camera.state.size, kMinInfiniteZoom);
    expect(
      tester.widget<TextField>(cameraField('Zoom')).controller!.text,
      '0.000001',
    );
    await tester.tap(cameraButton('Zoom in'));
    await tester.pumpAndSettle();
    expect(camera.state.size, closeTo(kMinInfiniteZoom * 1.1, 1e-15));

    await tester.enterText(cameraField('Zoom'), '100000');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(camera.state.size, 1000);
    Actions.invoke(
      tester.element(find.byType(ZoomView)),
      const ZoomIntent(reverse: true),
    );
    await tester.pumpAndSettle();
    expect(camera.state.size, closeTo(1000 / 1.1, 1e-9));
    await tester.tap(cameraButton('Zoom in'));
    await tester.pumpAndSettle();
    expect(camera.state.size, closeTo(1000, 1e-9));
  });

  testWidgets('calibrated 100% preserves A4 sizing and the camera at DPR 2', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'use_calibrated_zoom': true});
    const ratio = 2.0;
    tester.view.physicalSize = Size(1200 * ratio, 900 * ratio);
    tester.view.devicePixelRatio = ratio;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const channel = MethodChannel('linwood.dev/lw_sysapi');
    const dpi = 141.7;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method != 'getDisplayMetrics') return null;
      return {'dpiX': dpi, 'dpiY': dpi};
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final editor = await openEditor(
      tester,
      preferences: await loadCalibrationSettings(),
    );
    editor.transformCubit.rotate(pi / 6);
    final center = tester
        .getSize(find.byType(MainViewViewport))
        .center(Offset.zero);
    final documentCenter = editor.transformCubit.state.localToGlobal(center);
    await tester.tap(cameraButton('Reset zoom'));
    await tester.pumpAndSettle();
    final transform = editor.transformCubit.state;
    expect(
      AreaSizePreset.a4.width * transform.size * ratio * 25.4 / dpi,
      closeTo(210, 1e-9),
    );
    expect(
      AreaSizePreset.a4.height * transform.size * ratio * 25.4 / dpi,
      closeTo(297, 1e-9),
    );
    expect(transform.rotation, closeTo(pi / 6, 1e-9));
    expect(
      (transform.localToGlobal(center) - documentCenter).distance,
      lessThan(1e-6),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('calibrated zoom experiment gates controls and display queries', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 600);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({'use_calibrated_zoom': true});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannel('linwood.dev/lw_sysapi');
    var queries = 0;
    messenger.setMockMethodCallHandler(channel, (_) async {
      queries++;
      return {'dpiX': 192.0, 'dpiY': 192.0};
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final editor = await openEditor(
      tester,
      preferences: await loadCalibrationSettings(experimental: false),
    );
    await openCamera(tester, editor);
    final toggle = find.widgetWithText(SwitchListTile, 'Calibrated zoom');
    expect(toggle, findsNothing);
    expect(queries, 0);
    expect(
      tester.widget<TextField>(cameraField('Zoom')).controller!.text,
      '100',
    );
    await editor.settingsCubit.addFlag('calibratedZoom');
    await tester.pumpAndSettle();
    expect(toggle, findsOneWidget);
    expect(queries, greaterThan(0));
    expect(
      tester.widget<TextField>(cameraField('Zoom')).controller!.text,
      '50',
    );
    await editor.settingsCubit.removeFlag('calibratedZoom');
    await tester.pumpAndSettle();
    expect(toggle, findsNothing);
    expect(
      tester.widget<TextField>(cameraField('Zoom')).controller!.text,
      '100',
    );
    expect(editor.transformCubit.state.size, 1);
    final previousQueries = queries;
    tester.binding.handleMetricsChanged();
    await tester.pumpAndSettle();
    expect(queries, previousQueries);
    Actions.invoke(
      tester.element(find.byType(ZoomView)),
      const SettingsIntent(),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();
    expect(find.text('Calibrate display'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'settings calibration persists and overrides native display data',
    (tester) async {
      SharedPreferences.setMockInitialValues({'use_calibrated_zoom': true});
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const channel = MethodChannel('linwood.dev/lw_sysapi');
      var displayId = 'first';
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => {'dpiX': 127.0, 'dpiY': 127.0, 'displayId': displayId},
      );
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final editor = await openEditor(
        tester,
        preferences: await loadCalibrationSettings(),
      );
      Actions.invoke(
        tester.element(find.byType(ZoomView)),
        const SettingsIntent(),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Calibrate display'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Calibrate display'));
      await tester.pumpAndSettle();
      expect(find.byType(DisplayCalibrationDialog), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('display-calibration-method')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Measure the line').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('display-calibration-length')),
        '50',
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.byType(DisplayCalibrationDialog), findsNothing);
      expect(editor.transformCubit.state.size, 1);
      for (
        var i = 0;
        i < 3 && find.byType(SettingsPage).evaluate().isNotEmpty;
        i++
      ) {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      await tester.tap(cameraButton('Reset zoom'));
      await tester.pumpAndSettle();
      expect(
        editor.transformCubit.state.size,
        closeTo(4 * 25.4 / kCanvasUnitsPerInch, 1e-9),
      );
      displayId = 'second';
      tester.binding.handleMetricsChanged();
      await tester.pumpAndSettle();
      await tester.tap(cameraButton('Reset zoom'));
      await tester.pumpAndSettle();
      expect(
        editor.transformCubit.state.size,
        closeTo(
          127 / (kCanvasUnitsPerInch * tester.view.devicePixelRatio),
          1e-9,
        ),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'enabling calibrated zoom requests calibration without changing the camera',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const channel = MethodChannel('linwood.dev/lw_sysapi');
      messenger.setMockMethodCallHandler(channel, (_) async => null);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final editor = await openEditor(
        tester,
        preferences: await loadCalibrationSettings(),
      );
      await openCamera(tester, editor);
      expect(find.text('Calibrate display'), findsNothing);
      expect(tester.widget<Slider>(cameraZoomSlider()).value, 100);
      final toggle = find.widgetWithText(SwitchListTile, 'Calibrated zoom');
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(find.byType(DisplayCalibrationDialog), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('display-calibration-method')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Measure the line').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('display-calibration-length')),
        '50',
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(editor.settingsCubit.state.useCalibratedZoom, isTrue);
      expect(editor.transformCubit.state.size, 1);
      expect(
        tester.widget<Slider>(cameraZoomSlider()).value,
        closeTo(100 / (4 * 25.4 / kCanvasUnitsPerInch), 1e-9),
      );
      expect(
        tester.widget<TextField>(cameraField('Zoom')).controller!.text,
        '94.5',
      );
      editor.toolCubit.resetSelection(force: true);
      await tester.pumpAndSettle();
      await tester.tap(cameraButton('Reset zoom'));
      await tester.pumpAndSettle();
      expect(
        editor.transformCubit.state.size,
        closeTo(4 * 25.4 / kCanvasUnitsPerInch, 1e-9),
      );
      expect(
        tester.widget<TextField>(cameraField('Zoom')).controller!.text,
        '100',
      );
      await openCamera(tester, editor);
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(editor.settingsCubit.state.useCalibratedZoom, isFalse);
      expect(
        editor.transformCubit.state.size,
        closeTo(4 * 25.4 / kCanvasUnitsPerInch, 1e-9),
      );
      expect(
        tester.widget<Slider>(cameraZoomSlider()).value,
        closeTo(4 * 25.4 / kCanvasUnitsPerInch * 100, 1e-9),
      );
      expect(
        tester.widget<TextField>(cameraField('Zoom')).controller!.text,
        '105.8',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('calibrated overlay and shortcuts enforce the real zoom limits', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 600);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({'use_calibrated_zoom': true});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannel('linwood.dev/lw_sysapi');
    var dpi = 288.0;
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => {'dpiX': dpi, 'dpiY': dpi},
    );
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final editor = await openEditor(
      tester,
      preferences: await loadCalibrationSettings(),
    );
    await tester.pumpAndSettle();
    final field = cameraField('Zoom');
    expect(tester.widget<TextField>(field).controller!.text, '33.3');
    dpi = 192;
    tester.binding.handleMetricsChanged();
    await tester.pumpAndSettle();
    expect(editor.transformCubit.state.size, 1);
    expect(tester.widget<TextField>(field).controller!.text, '50');
    dpi = 288;
    tester.binding.handleMetricsChanged();
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller!.text, '33.3');
    await tester.enterText(field, '100');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(editor.transformCubit.state.size, 3);
    final slider = find.descendant(
      of: find.byKey(const ValueKey('camera-zoom')),
      matching: find.byType(Slider),
    );
    final zoomSlider = tester.widget<Slider>(slider);
    expect(zoomSlider.min, closeTo(100 / 30, 1e-9));
    expect(zoomSlider.max, closeTo(1000 / 3, 1e-9));
    zoomSlider.onChanged!(zoomSlider.max);
    await tester.pumpAndSettle();
    expect(editor.transformCubit.state.size, 10);
    expect(
      tester.widget<IconButton>(cameraButton('Zoom in')).onPressed,
      isNull,
    );
    for (final invalid in ['400', '1']) {
      await tester.enterText(field, invalid);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.size, 10);
      expect(tester.widget<TextField>(field).decoration?.errorText, isNotNull);
    }
    final currentSlider = tester.widget<Slider>(slider);
    currentSlider.onChanged!(currentSlider.min);
    await tester.pumpAndSettle();
    expect(editor.transformCubit.state.size, closeTo(.1, 1e-9));
    expect(
      tester.widget<IconButton>(cameraButton('Zoom out')).onPressed,
      isNull,
    );
    Actions.invoke(
      tester.element(find.byType(ZoomView)),
      const ZoomIntent(reverse: true),
    );
    await tester.pumpAndSettle();
    expect(editor.transformCubit.state.size, closeTo(.1, 1e-9));
    Actions.invoke(
      tester.element(find.byType(ZoomView)),
      const ZoomIntent(reset: true),
    );
    await tester.pumpAndSettle();
    expect(editor.transformCubit.state.size, 3);
    Actions.invoke(tester.element(find.byType(ZoomView)), const ZoomIntent());
    await tester.pumpAndSettle();
    expect(editor.transformCubit.state.size, closeTo(3.3, 1e-9));
    await openCamera(tester, editor);
    final panelSlider = tester.widget<Slider>(cameraZoomSlider());
    expect(panelSlider.value, closeTo(110, 1e-9));
    expect(panelSlider.min, closeTo(100 / 30, 1e-9));
    expect(panelSlider.max, closeTo(1000 / 3, 1e-9));
    panelSlider.onChangeEnd!(100);
    await tester.pumpAndSettle();
    expect(editor.transformCubit.state.size, 3);
    expect(tester.widget<TextField>(field).controller!.text, '100');
    panelSlider.onChangeEnd!(panelSlider.max);
    await tester.pumpAndSettle();
    expect(editor.transformCubit.state.size, 10);
    panelSlider.onChangeEnd!(panelSlider.min);
    await tester.pumpAndSettle();
    expect(editor.transformCubit.state.size, .1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'mobile camera controls auto hides and returns for camera changes',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final editor = await openEditor(tester);
      expect(cameraField('Zoom'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(cameraField('Zoom'), findsNothing);

      editor.transformCubit.size(2);
      await tester.pumpAndSettle();
      expect(cameraField('Zoom'), findsOneWidget);
      await tester.tap(cameraField('Zoom'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(cameraField('Zoom'), findsOneWidget);
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(cameraField('Zoom'), findsNothing);

      editor.transformCubit.rotate(0.5);
      await tester.pumpAndSettle();
      expect(cameraField('Rotation'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'zoom panel steps, limits and reset keep the canvas center fixed',
    (tester) async {
      when(() => settingsCubit.state).thenReturn(
        const ButterflySettings(defaultTemplate: 'default', zoomStep: 0.1),
      );
      final editor = await openEditor(tester);
      final center = tester
          .getSize(find.byType(MainViewViewport))
          .center(Offset.zero);
      final documentCenter = editor.transformCubit.state.localToGlobal(center);
      expect(
        tester.widget<IconButton>(cameraButton('Reset zoom')).onPressed,
        isNull,
      );
      await tester.tap(cameraButton('Zoom in'));
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.size, closeTo(1.1, 1e-9));
      expect(
        editor.transformCubit.state.localToGlobal(center).dx,
        closeTo(documentCenter.dx, 1e-6),
      );
      expect(
        editor.transformCubit.state.localToGlobal(center).dy,
        closeTo(documentCenter.dy, 1e-6),
      );
      await tester.tap(cameraButton('Zoom out'));
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.size, closeTo(1, 1e-9));
      editor.transformCubit.size(10);
      await tester.pumpAndSettle();
      expect(
        tester.widget<IconButton>(cameraButton('Zoom in')).onPressed,
        isNull,
      );
      await tester.tap(cameraButton('Reset zoom'));
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.size, 1);
      editor.transformCubit.size(0.1);
      await tester.pumpAndSettle();
      expect(
        tester.widget<IconButton>(cameraButton('Zoom out')).onPressed,
        isNull,
      );
    },
  );

  testWidgets(
    'zoom input supports Ctrl+A, partial input and finite clamped values',
    (tester) async {
      final editor = await openEditor(tester);
      final field = cameraField('Zoom');
      await tester.tap(field);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      final controller = tester.widget<TextField>(field).controller!;
      expect(controller.selection.start, 0);
      expect(controller.selection.end, controller.text.length);
      await tester.enterText(field, '');
      await tester.pump();
      expect(controller.text, '');
      editor.transformCubit.rotate(0.3);
      await tester.pump();
      expect(controller.text, '');
      await tester.enterText(field, '125,5');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.size, 1.255);
      await tester.enterText(field, 'NaN');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.size, 1.255);
      await tester.enterText(field, '9999');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.size, 1.255);
      expect(tester.widget<TextField>(field).decoration?.errorText, isNotNull);
      await tester.enterText(field, '1000');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.size, 10);
      expect(controller.text, '1000');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'rotation row follows camera state, edits angles and resets independently',
    (tester) async {
      final editor = await openEditor(tester);
      expect(cameraField('Rotation'), findsNothing);
      editor.transformCubit.rotate(16 * pi / 180);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(cameraField('Rotation')).controller!.text,
        '16',
      );
      final center = tester
          .getSize(find.byType(MainViewViewport))
          .center(Offset.zero);
      final documentCenter = editor.transformCubit.state.localToGlobal(center);
      await tester.tap(cameraButton('Rotate right'));
      await tester.pumpAndSettle();
      expect(
        editor.transformCubit.state.rotation,
        closeTo((16 + settingsCubit.state.rotationStep) * pi / 180, 1e-6),
      );
      await tester.enterText(cameraField('Rotation'), '-');
      await tester.pump();
      expect(
        tester.widget<TextField>(cameraField('Rotation')).controller!.text,
        '-',
      );
      await tester.enterText(cameraField('Rotation'), '-45');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.rotation, closeTo(-pi / 4, 1e-6));
      editor.transformCubit.size(2, center);
      await tester.pumpAndSettle();
      await tester.tap(cameraButton('Reset zoom'));
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.rotation, closeTo(-pi / 4, 1e-6));
      await tester.tap(cameraButton('Reset rotation'));
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.rotation, closeTo(0, 1e-6));
      expect(editor.transformCubit.state.size, 1);
      expect(
        (editor.transformCubit.state.localToGlobal(center) - documentCenter)
            .distance,
        lessThan(1e-6),
      );
      expect(cameraField('Rotation'), findsNothing);
    },
  );

  testWidgets(
    'camera numbers round for display without rounding the transform',
    (tester) async {
      final editor = await openEditor(tester);
      editor.transformCubit.size(1.23456789);
      editor.transformCubit.rotate(12.3456789 * pi / 180);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(cameraField('Zoom')).controller!.text,
        '123.5',
      );
      expect(
        tester.widget<TextField>(cameraField('Rotation')).controller!.text,
        '12.3',
      );
      expect(editor.transformCubit.state.size, closeTo(1.23456789, 1e-9));
      expect(
        editor.transformCubit.state.rotation,
        closeTo(12.3456789 * pi / 180, 1e-9),
      );
      await tester.enterText(cameraField('Zoom'), '125.4567');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(cameraField('Zoom')).controller!.text,
        '125.5',
      );
      expect(editor.transformCubit.state.size, closeTo(1.254567, 1e-9));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'camera sliders change zoom and rotation and reset independently',
    (tester) async {
      when(() => settingsCubit.state).thenReturn(
        const ButterflySettings(
          defaultTemplate: 'default',
          zoomPanelControls: ZoomPanelControls.slider,
          rotationDisplay: RotationDisplay.always,
        ),
      );
      final editor = await openEditor(tester);
      editor.inputCubit.detectPen(true);
      await tester.pumpAndSettle();
      final slider = find.descendant(
        of: find.byKey(const ValueKey('camera-zoom')),
        matching: find.byType(Slider),
      );
      await tester.drag(slider, const Offset(30, 0));
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.size, greaterThan(1));
      final zoom = editor.transformCubit.state.size;
      final rotationSlider = find.descendant(
        of: find.byKey(const ValueKey('camera-rotation')),
        matching: find.byType(Slider),
      );
      await tester.tapAt(
        tester.getCenter(rotationSlider) + const Offset(10, 0),
      );
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.rotation, greaterThan(0));
      expect(editor.transformCubit.state.size, zoom);
      await tester.tap(cameraButton('Reset zoom'));
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.size, 1);
      expect(editor.transformCubit.state.rotation, greaterThan(0));
      await tester.tap(cameraButton('Reset rotation'));
      await tester.pumpAndSettle();
      expect(editor.transformCubit.state.rotation, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'rotation drag follows the configured binding and stops using the default',
    (tester) async {
      await tester.runAsync(() async {
        await keybinder.ready;
        await keybinder.updateBinding(
          rotateDragShortcut.id,
          const SingleActivator(LogicalKeyboardKey.keyR, alt: true),
        );
      });
      addTearDown(() => keybinder.resetBinding(rotateDragShortcut.id));
      final editor = await openEditor(tester);
      final center = tester.getCenter(find.byType(MainViewViewport));

      Future<void> drag() async {
        final gesture = await tester.startGesture(
          center + const Offset(100, 0),
          kind: PointerDeviceKind.mouse,
        );
        await gesture.moveTo(center + const Offset(0, 100));
        await gesture.up();
        await tester.pumpAndSettle();
      }

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      await drag();
      expect(editor.transformCubit.state.rotation, 0);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyR);
      await drag();
      expect(editor.transformCubit.state.rotation, closeTo(pi / 2, 1e-6));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyR);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      expect(editor.inputCubit.state.pointers, isEmpty);
    },
  );

  testWidgets(
    'Shift+Space drag rotates without drawing and restores normal input',
    (tester) async {
      final editor = await openEditor(tester);
      final bloc = observer.lastDocumentBloc!;
      await editor.toolCubit.changeTool(
        editor,
        bloc,
        index: 1,
        allowBake: false,
      );
      await tester.pumpAndSettle();
      final viewport = find.byType(MainViewViewport);
      final center = tester.getCenter(viewport);
      final localCenter = tester.getSize(viewport).center(Offset.zero);
      final documentCenter = editor.transformCubit.state.localToGlobal(
        localCenter,
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      final gesture = await tester.startGesture(
        center + const Offset(100, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await gesture.moveTo(center + const Offset(0, 100));
      await tester.pump();
      expect(editor.transformCubit.state.rotation, closeTo(pi / 2, 1e-6));
      expect(
        (editor.transformCubit.state.localToGlobal(localCenter) -
                documentCenter)
            .distance,
        lessThan(1e-6),
      );
      // The drag remains a camera gesture when the keys are released first.
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await gesture.up();
      await tester.pumpAndSettle();
      expect((bloc.state as DocumentLoadSuccess).page.content, isEmpty);
      expect(editor.inputCubit.state.pointers, isEmpty);
      final stroke = await tester.startGesture(
        center,
        kind: PointerDeviceKind.mouse,
      );
      await stroke.moveBy(const Offset(50, 30));
      await stroke.up();
      await tester.pumpAndSettle();
      expect((bloc.state as DocumentLoadSuccess).page.content, hasLength(1));
      await tester.pump(const Duration(seconds: 4));
    },
  );

  // Issue #1304: exercise the overlapping bindings together, including Windows
  // key repeat and releasing the keyboard chord before the mouse button.
  for (final smoothNavigation in [false, true]) {
    for (final spaceFirst in [false, true]) {
      for (final releaseOrder in ['mouse', 'space', 'shift']) {
        testWidgets(
          'Shift+Space with Space hand hold: '
          '${spaceFirst ? 'Space' : 'Shift'} pressed first, '
          '$releaseOrder released first, smoothNavigation=$smoothNavigation',
          (tester) async {
            when(() => settingsCubit.state).thenReturn(
              ButterflySettings(
                defaultTemplate: 'default',
                flags: [if (smoothNavigation) 'smoothNavigation'],
                inputConfiguration: InputConfiguration(
                  holdShortcuts: [
                    HoldShortcut(
                      keyId: LogicalKeyboardKey.space.keyId,
                      mapping: const InputMapping(InputMapping.handToolValue),
                    ),
                  ],
                ),
              ),
            );
            final editor = await openEditor(tester);
            final bloc = observer.lastDocumentBloc!;
            await editor.toolCubit.changeTool(
              editor,
              bloc,
              index: 1,
              allowBake: false,
            );
            await tester.pumpAndSettle();
            final viewport = find.byType(MainViewViewport);
            final center = tester.getCenter(viewport);
            final localCenter = tester.getSize(viewport).center(Offset.zero);

            Future<void> keyDown(LogicalKeyboardKey key) =>
                tester.sendKeyDownEvent(key, platform: 'windows');
            Future<void> keyUp(LogicalKeyboardKey key) =>
                tester.sendKeyUpEvent(key, platform: 'windows');

            // First use Space alone so the hand mapping is actually exercised
            // before switching to the overlapping rotation shortcut.
            await keyDown(LogicalKeyboardKey.space);
            final pan = await tester.startGesture(
              center,
              kind: PointerDeviceKind.mouse,
            );
            await tester.pump();
            expect(editor.toolCubit.state.temporaryHandler, isA<HandHandler>());
            final beforePan = editor.transformCubit.state.position;
            await pan.moveBy(const Offset(30, 0));
            await tester.pump(const Duration(milliseconds: 16));
            await pan.moveBy(const Offset(30, 0));
            await tester.pump(const Duration(milliseconds: 16));
            expect(editor.transformCubit.state.position, isNot(beforePan));
            await pan.up();
            await keyUp(LogicalKeyboardKey.space);
            await tester.pumpAndSettle();
            expect(editor.toolCubit.state.temporaryHandler, isNull);

            final firstKey = spaceFirst
                ? LogicalKeyboardKey.space
                : LogicalKeyboardKey.shiftLeft;
            final secondKey = spaceFirst
                ? LogicalKeyboardKey.shiftLeft
                : LogicalKeyboardKey.space;
            await keyDown(firstKey);
            await keyDown(secondKey);
            final documentCenter = editor.transformCubit.state.localToGlobal(
              localCenter,
            );
            final zoom = editor.transformCubit.state.size;
            final rotation = await tester.startGesture(
              center + const Offset(100, 0),
              kind: PointerDeviceKind.mouse,
            );
            await tester.pump();
            await rotation.moveTo(center + const Offset(0, 100));
            await tester.pump(const Duration(milliseconds: 16));
            expect(editor.transformCubit.state.rotation, closeTo(pi / 2, 1e-6));
            expect(editor.transformCubit.state.size, zoom);
            expect(editor.toolCubit.state.temporaryHandler, isNull);

            for (var repeat = 0; repeat < 3; repeat++) {
              await tester.sendKeyRepeatEvent(
                LogicalKeyboardKey.space,
                platform: 'windows',
              );
              await tester.pump(const Duration(milliseconds: 100));
            }
            expect(editor.transformCubit.state.rotation, closeTo(pi / 2, 1e-6));
            expect(editor.transformCubit.state.size, zoom);
            expect(
              (editor.transformCubit.state.localToGlobal(localCenter) -
                      documentCenter)
                  .distance,
              lessThan(1e-6),
            );

            if (releaseOrder == 'mouse') {
              await rotation.up();
              await keyUp(secondKey);
              await keyUp(firstKey);
            } else {
              final releaseFirst = releaseOrder == 'space'
                  ? LogicalKeyboardKey.space
                  : LogicalKeyboardKey.shiftLeft;
              final releaseSecond = releaseOrder == 'space'
                  ? LogicalKeyboardKey.shiftLeft
                  : LogicalKeyboardKey.space;
              await keyUp(releaseFirst);
              await keyUp(releaseSecond);
              // The current interaction lasts until pointer up,
              // even after both keyboard keys have been released.
              await rotation.moveTo(center + const Offset(-100, 100));
              await tester.pump(const Duration(milliseconds: 16));
              expect(
                editor.transformCubit.state.rotation,
                closeTo(3 * pi / 4, 1e-6),
              );
              await rotation.up();
            }
            await tester.pumpAndSettle();
            expect(editor.inputCubit.state.pointers, isEmpty);
            expect(editor.inputCubit.state.buttons, isNull);
            expect(editor.toolCubit.state.temporaryHandler, isNull);
            expect((bloc.state as DocumentLoadSuccess).page.content, isEmpty);
            expect(editor.transformCubit.state.size, zoom);

            final releasedCamera = editor.transformCubit.state;
            await tester.sendEventToBinding(
              PointerHoverEvent(
                position: center + const Offset(50, 50),
                kind: PointerDeviceKind.mouse,
              ),
            );
            await tester.pump(const Duration(seconds: 4));
            expect(
              editor.transformCubit.state.position,
              releasedCamera.position,
            );
            expect(
              editor.transformCubit.state.rotation,
              releasedCamera.rotation,
            );
            expect(editor.transformCubit.state.size, releasedCamera.size);
            expect(editor.transformCubit.state.friction, isNull);

            final stroke = await tester.startGesture(
              center,
              kind: PointerDeviceKind.mouse,
            );
            await stroke.moveBy(const Offset(50, 30));
            await stroke.up();
            await tester.pumpAndSettle();
            expect(
              (bloc.state as DocumentLoadSuccess).page.content,
              hasLength(1),
            );
            expect(
              editor.transformCubit.state.position,
              releasedCamera.position,
            );
            expect(
              editor.transformCubit.state.rotation,
              releasedCamera.rotation,
            );
            expect(editor.transformCubit.state.size, releasedCamera.size);
            expect(tester.takeException(), isNull);
            await tester.pump(const Duration(seconds: 4));
          },
          variant: TargetPlatformVariant.only(TargetPlatform.windows),
        );
      }
    }
  }

  testWidgets('replacing document route closes document bloc', (tester) async {
    var fileRefreshes = 0;
    final subscription = fileSystem.onDocumentClosed.listen(
      (_) => fileRefreshes++,
    );
    addTearDown(subscription.cancel);
    await tester.pumpWidget(buildApp());

    for (var i = 1; i <= 3; i++) {
      await tester.tap(find.byKey(const ValueKey('open-document')));
      await pumpUntil(
        tester,
        () =>
            find.byType(ProjectPage).evaluate().isNotEmpty &&
            observer.documentBlocCreates == i,
        'document open $i',
      );
      await tester.pump(const Duration(seconds: 1));

      router.go('/');
      await pumpUntil(
        tester,
        () =>
            find.byType(ProjectPage).evaluate().isEmpty &&
            find.byType(ProjectPage, skipOffstage: false).evaluate().isEmpty &&
            observer.documentBlocCloses == i,
        'document close $i',
      );
    }

    expect(observer.documentBlocCreates, 3);
    expect(observer.documentBlocCloses, 3);
    expect(fileRefreshes, 3);
  });

  testWidgets('browser history navigation guards and saves unsaved edits', (
    tester,
  ) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(defaultTemplate: 'default', autosave: false),
    );
    final system = fileSystem.buildDocumentSystem();
    await system.updateFile(
      'lifecycle.bfly',
      DocumentDefaults.createDocument(name: 'Lifecycle test').toFile(),
    );
    await tester.pumpWidget(
      buildApp(readLocalFile: true, guardDocumentExit: true),
    );
    await tester.tap(find.byKey(const ValueKey('open-document')));
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'document open',
    );
    await tester.pumpAndSettle();
    final bloc = observer.lastDocumentBloc!;
    bloc.add(ElementsCreated([PenElement()]));
    await pumpUntil(
      tester,
      () => observer.lastSaveCubit?.state.saved == SaveState.unsaved,
      'unsaved edit',
    );
    expect((bloc.state as DocumentLoadSuccess).page.content, hasLength(1));

    await tester.binding.handlePushRoute('/');
    await tester.pumpAndSettle();
    expect(find.text('There are unsaved changes'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectPage), findsOneWidget);
    expect((bloc.state as DocumentLoadSuccess).page.content, hasLength(1));

    await tester.binding.handlePushRoute('/');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
    await pumpUntil(
      tester,
      () => find.byKey(const ValueKey('open-document')).evaluate().isNotEmpty,
      'return home after saving',
    );
    final saved = await system.getAsset('lifecycle.bfly');
    final note = (saved as FileSystemFile<NoteFile>).data!.load()!;
    expect(note.getPage(note.getPages(true).single)?.content, hasLength(1));
  });

  for (final brokenPage in [true, false]) {
    testWidgets(
      'unreadable ${brokenPage ? "page" : "info"} never opens an empty editor',
      (tester) async {
        final system = fileSystem.buildDocumentSystem();
        final note = DocumentDefaults.createDocument(name: 'Important');
        final broken = brokenPage
            ? note
                  .setRawPage(
                    utf8.encode('{"layers":42}'),
                    note.getPages(true).single,
                  )
                  .$1
            : note.setAsset(kInfoArchiveFile, utf8.encode('{"tools":42}'));
        final original = broken.toFile();
        await system.updateFile('/important.bfly', original);
        await tester.pumpWidget(buildApp(readLocalFile: true));
        router.go('/local/important.bfly');
        await pumpUntil(
          tester,
          () => observer.lastDocumentBloc != null,
          'invalid note lookup',
        );
        await tester.pumpAndSettle();
        expect(observer.lastDocumentBloc!.state, isA<DocumentLoadFailure>());
        expect(find.byType(PadAppBar), findsNothing);
        await tester.tap(find.widgetWithText(ElevatedButton, 'Back'));
        await tester.pumpAndSettle();
        final stored = await system.getAsset(
          '/important.bfly',
        ) as FileSystemFile<NoteFile>;
        expect(stored.data!.data, original.data);
      },
    );
  }

  for (final path in ['missing.bfly', 'notes/Missing note.tbfly']) {
    testWidgets('missing note link $path does not open a new document', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(readLocalFile: true, guardDocumentExit: true),
      );
      router.go('/local/$path');
      await pumpUntil(
        tester,
        () => observer.lastDocumentBloc != null,
        'missing note lookup',
      );
      await tester.pumpAndSettle();

      expect(observer.lastDocumentBloc!.state, isA<DocumentLoadFailure>());
      expect(find.text('Could not find the note “$path”.'), findsOneWidget);
      expect(find.byType(PadAppBar), findsNothing);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Back'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('open-document')), findsOneWidget);
      expect(await fileSystem.buildDocumentSystem().getAsset(path), isNull);
      verifyNever(() => settingsCubit.addRecentHistory(any()));
    });
  }

  testWidgets('a local link to an existing .bfly folder still targets it', (
    tester,
  ) async {
    await fileSystem.buildDocumentSystem().updateFile(
      '/notebook.bfly/Existing.bfly',
      DocumentDefaults.createDocument(name: 'Existing').toFile(),
    );
    await tester.pumpWidget(buildApp(readLocalFile: true));
    router.go('/local/notebook.bfly');
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'existing folder open',
    );
    await tester.pumpAndSettle();
    final save = observer.lastDocumentBloc!.editorController.saveCubit;
    expect(save.state.isCreating, isTrue);
    expect(save.state.location.isEmpty, isTrue);
    expect(save.initialDirectory, 'notebook.bfly');
  });

  testWidgets('extensionless notes autosave as bfly in their parent', (
    tester,
  ) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        delayedAutosave: false,
      ),
    );
    final original = DocumentDefaults.createDocument(name: 'Important note');
    await fileSystem.buildDocumentSystem().updateFile(
      '/notes/Important note',
      original.toFile(),
    );
    await tester.pumpWidget(buildApp(readLocalFile: true));
    router.go('/local/notes/Important note');
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'extensionless document open',
    );
    await tester.pump(const Duration(seconds: 1));
    final bloc = observer.lastDocumentBloc!;
    expect(bloc.editorController.saveCubit.state.location.isEmpty, isTrue);
    expect((bloc.state as DocumentLoadSuccess).metadata.directory, isEmpty);

    bloc.add(const DocumentDescriptionChanged(name: 'Edited important note'));
    await pumpUntil(
      tester,
      () =>
          bloc.editorController.saveCubit.state.location.path ==
              '/notes/Edited important note.bfly' &&
          bloc.editorController.saveCubit.state.saved == SaveState.saved,
      'extensionless document autosave',
    );

    final saved = await fileSystem.buildDocumentSystem().getAsset(
      '/notes/Edited important note.bfly',
    );
    expect(saved, isA<FileSystemFile<NoteFile>>());
    expect(
      (saved as FileSystemFile<NoteFile>).data?.load()?.name,
      'Edited important note',
    );
    expect(saved.data?.load()?.getMetadata()?.directory, isEmpty);
    expect(
      await fileSystem.buildDocumentSystem().getAsset('/notes/Important note'),
      isA<FileSystemFile<NoteFile>>(),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('native notes open writable at their device path', (
    tester,
  ) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(defaultTemplate: 'default', autosave: false),
    );
    const path = '/mnt/notes/Important note.tbfly';
    final system = fileSystem.buildDocumentSystem();
    final original = DocumentDefaults.createDocument(name: 'Device note');
    await system.saveAbsolute(path, original.toFile(isTextBased: true).data);
    await tester.pumpWidget(buildApp());
    router.goNamed('native', queryParameters: {'path': path});
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'native document open',
    );
    final bloc = observer.lastDocumentBloc!;
    expect(
      bloc.editorController.saveCubit.state.location,
      AssetLocation.local(path, true),
    );
    expect(bloc.editorController.saveCubit.state.saved, SaveState.saved);
    bloc.add(const DocumentDescriptionChanged(name: 'Edited device note'));
    await pumpUntil(
      tester,
      () => bloc.editorController.saveCubit.state.saved == SaveState.unsaved,
      'device note becomes unsaved after editing',
    );
  });

  for (final autosave in [false, true]) {
    testWidgets(
      'failed ${autosave ? 'autosave' : 'manual save'} reports once and allows retry',
      (tester) async {
        final storage = FailingNameCheckFileSystem()..rejectNames = true;
        fileSystem = MockButterflyFileSystem(
          settingsCubit: settingsCubit,
          documents: storage,
        );
        when(() => settingsCubit.state).thenReturn(
          ButterflySettings(
            defaultTemplate: 'default',
            autosave: autosave,
            delayedAutosave: false,
          ),
        );
        await tester.pumpWidget(buildApp());
        router.go('/new');
        await pumpUntil(
          tester,
          () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
          'new document open',
        );
        await tester.pumpAndSettle();
        final bloc = observer.lastDocumentBloc!;
        final save = bloc.editorController.saveCubit;
        final strings = AppLocalizations.of(
          tester.element(find.byType(ProjectPage)),
        );
        final warning = find.text(strings.noteSaveFailed);
        bloc.add(const DocumentDescriptionChanged(name: 'Draft'));
        await tester.pumpAndSettle();
        if (!autosave) await pressControlKey(tester, LogicalKeyboardKey.keyS);
        await pumpUntil(
          tester,
          () => warning.evaluate().isNotEmpty,
          'save failure',
        );
        expect(save.state.saved, SaveState.unsaved);
        expect(save.state.location.isEmpty, isTrue);
        await pressControlKey(tester, LogicalKeyboardKey.keyS);
        await pumpUntil(
          tester,
          () => save.state.saved == SaveState.unsaved,
          'retry failure',
        );
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(warning, findsNothing);
        storage.rejectNames = false;
        await pressControlKey(tester, LogicalKeyboardKey.keyS);
        await pumpUntil(
          tester,
          () => save.state.saved == SaveState.saved,
          'successful retry',
        );
        expect(save.state.location.fileName, 'Draft.bfly');
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('new documents retain their target save folder', (tester) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        delayedAutosave: false,
      ),
    );
    await tester.pumpWidget(buildApp());
    router.go('/new?directory=/notebook');
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'new document open',
    );
    await tester.pump(const Duration(seconds: 1));
    final bloc = observer.lastDocumentBloc!;
    expect(bloc.editorController.saveCubit.state.isCreating, isTrue);

    bloc.add(const DocumentDescriptionChanged(name: 'Created note'));
    await pumpUntil(
      tester,
      () =>
          bloc.editorController.saveCubit.state.location.path ==
              '/notebook/Created note.bfly' &&
          bloc.editorController.saveCubit.state.saved == SaveState.saved,
      'new document autosave',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('new documents can target a folder ending in .bfly', (
    tester,
  ) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        delayedAutosave: false,
      ),
    );
    final document = DocumentDefaults.createDocument(name: 'Created note');
    await tester.pumpWidget(
      buildApp(
        embedDocument: document.setMetadata(
          document.getMetadata()!.copyWith(directory: '/template-only'),
        ),
      ),
    );
    router.go('/new?directory=/notebook.bfly');
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'new document open',
    );
    await tester.pump(const Duration(seconds: 1));
    final bloc = observer.lastDocumentBloc!;
    expect(bloc.editorController.saveCubit.state.location.isEmpty, isTrue);
    expect(
      (bloc.state as DocumentLoadSuccess).metadata.directory,
      '/template-only',
    );
    bloc.add(const DocumentDescriptionChanged(name: 'Saved note'));
    await pumpUntil(
      tester,
      () =>
          bloc.editorController.saveCubit.state.location.path ==
              '/notebook.bfly/Saved note.bfly' &&
          bloc.editorController.saveCubit.state.saved == SaveState.saved,
      'new document autosave',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'editing a new title preserves the target folder and its other notes',
    (tester) async {
      when(() => settingsCubit.state).thenReturn(
        const ButterflySettings(defaultTemplate: 'default', autosave: false),
      );
      when(
        () => settingsCubit.moveAssetReferences(
          any(),
          any(),
          directory: any(named: 'directory'),
        ),
      ).thenAnswer((_) async {});
      final sibling = DocumentDefaults.createDocument(
        name: 'Keep this important note',
      );
      await fileSystem.buildDocumentSystem().updateFile(
        '/notebook/Other.bfly',
        sibling.toFile(),
      );
      await tester.pumpWidget(buildApp());
      router.go('/new?directory=/notebook');
      await pumpUntil(
        tester,
        () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
        'new document',
      );
      await tester.pump(const Duration(seconds: 1));
      final bloc = observer.lastDocumentBloc!;
      expect(bloc.editorController.saveCubit.state.isCreating, isTrue);
      final titleField = find.byWidgetPredicate(
        (widget) =>
            widget is TextFormField &&
            widget.controller?.text == 'Lifecycle test',
      );
      expect(titleField, findsOneWidget);
      await tester.enterText(titleField, 'Renamed');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await pumpUntil(
        tester,
        () => (bloc.state as DocumentLoadSuccess).metadata.name == 'Renamed',
        'title rename',
      );
      await tester.runAsync(() => bloc.save(force: true));
      final surviving = await fileSystem.buildDocumentSystem().getAsset(
        '/notebook/Other.bfly',
      );
      expect(
        surviving,
        isA<FileSystemFile<NoteFile>>(),
        reason: 'Title rename must not recursively delete the selected folder',
      );
      expect(
        bloc.editorController.saveCubit.state.location.path,
        '/notebook/Renamed.bfly',
      );
    },
  );

  testWidgets(
    'title rename preserves conflicting notes and handles duplicate submissions',
    (tester) async {
      var referencesMoved = false;
      when(() => settingsCubit.state).thenReturn(
        const ButterflySettings(defaultTemplate: 'default', autosave: false),
      );
      when(
        () => settingsCubit.moveAssetReferences(
          any(),
          any(),
          directory: any(named: 'directory'),
        ),
      ).thenAnswer((_) async {
        referencesMoved = true;
      });
      final system = fileSystem.buildDocumentSystem();
      await system.updateFile(
        '/notebook/Existing.bfly',
        DocumentDefaults.createDocument(name: 'Keep this note').toFile(),
      );
      await tester.pumpWidget(buildApp());
      router.go('/new?directory=/notebook');
      await pumpUntil(
        tester,
        () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
        'new document',
      );
      await tester.pump(const Duration(seconds: 1));
      final bloc = observer.lastDocumentBloc!;
      await tester.runAsync(() => bloc.save(force: true));
      expect(bloc.editorController.saveCubit.state.isCreating, isTrue);
      final previousLocation = bloc.editorController.saveCubit.state.location;
      final titleField = find.byWidgetPredicate(
        (widget) =>
            widget is TextFormField &&
            widget.controller?.text == 'Lifecycle test',
      );
      await tester.enterText(titleField, 'Existing');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      bloc.editorController.focusNode.requestFocus();
      await pumpUntil(
        tester,
        () =>
            (bloc.state as DocumentLoadSuccess).metadata.name == 'Existing' &&
            referencesMoved,
        'title rename',
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        bloc.editorController.saveCubit.state.location.path,
        '/notebook/Existing (1).bfly',
      );
      final original = await system.getAsset(
        '/notebook/Existing.bfly',
      ) as FileSystemFile<NoteFile>;
      expect(original.data!.load()!.name, 'Keep this note');
      final renamed = await system.getAsset(
        '/notebook/Existing (1).bfly',
      ) as FileSystemFile<NoteFile>;
      expect(renamed.data!.load()!.name, 'Existing');
      expect(await system.getAsset(previousLocation.path), isNull);
      expect(await system.getAsset('/notebook/Existing (2).bfly'), isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('cache budget changes apply to the open document', (
    tester,
  ) async {
    var settings = const ButterflySettings(
      defaultTemplate: 'default',
      imageCacheSizeMiB: 768,
    );
    final changes = StreamController<ButterflySettings>.broadcast();
    addTearDown(changes.close);
    when(() => settingsCubit.state).thenAnswer((_) => settings);
    when(() => settingsCubit.stream).thenAnswer((_) => changes.stream);
    final editor = await openEditor(tester);
    final assets = editor.activeDocumentState!.assetService;
    expect(assets.maxImageCacheBytes, 768 << 20);
    settings = settings.copyWith(imageCacheSizeMiB: 128);
    changes.add(settings);
    await tester.pumpAndSettle();
    expect(assets.maxImageCacheBytes, 128 << 20);
  });

  testWidgets('Flutter pressure and hiding the editor trim document images', (
    tester,
  ) async {
    final editor = await openEditor(tester);
    final assets = editor.activeDocumentState!.assetService;
    Future<void> cacheImage() async {
      await tester.runAsync(() async {
        final png = img.encodePng(img.Image(width: 4, height: 4));
        final data = NoteData(Archive()).setAsset('photo.png', png);
        (await assets.getImage('photo.png', data))!.dispose();
      });
      expect(assets.cachedImageBytes, 64);
    }

    await cacheImage();
    tester.binding.handleMemoryPressure();
    expect(assets.cachedImageBytes, 0);
    await cacheImage();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    expect(assets.cachedImageBytes, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  });

  testWidgets('backgrounding respects disabled autosave', (tester) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(defaultTemplate: 'default', autosave: false),
    );
    await tester.pumpWidget(buildApp());
    await tester.tap(find.byKey(const ValueKey('open-document')));
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'document open',
    );

    final bloc = observer.lastDocumentBloc!;
    final saves = bloc.editorController.saveCubit;
    bloc.add(const DocumentDescriptionChanged(name: 'Unsaved in background'));
    await pumpUntil(
      tester,
      () => saves.state.saved == SaveState.unsaved,
      'unsaved edit',
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    // Wait behind any writes queued by the lifecycle callbacks.
    await saves.savingLock.synchronized(() async {});
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await saves.savingLock.synchronized(() async {});

    final system = fileSystem.buildDocumentSystem();
    expect(await system.getAsset('lifecycle.bfly'), isNull);
    expect(saves.state.saved, SaveState.unsaved);

    await bloc.save();
    final saved = await system.getAsset('lifecycle.bfly');
    expect(saved, isA<FileSystemFile<NoteFile>>());
  });

  testWidgets('backgrounding flushes a delayed autosave', (tester) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        autosaveDelaySeconds: 1800,
      ),
    );
    await tester.pumpWidget(buildApp());
    await tester.tap(find.byKey(const ValueKey('open-document')));
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'document open',
    );

    final bloc = observer.lastDocumentBloc!;
    bloc.add(const DocumentDescriptionChanged(name: 'Saved in background'));
    await pumpUntil(
      tester,
      () => bloc.editorController.saveCubit.state.isSaveDelayed,
      'delayed autosave',
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await pumpUntil(
      tester,
      () => bloc.editorController.saveCubit.state.saved == SaveState.saved,
      'background save',
    );

    final saved = await fileSystem.buildDocumentSystem().getAsset(
      'lifecycle.bfly',
    );
    expect(saved, isA<FileSystemFile<NoteFile>>());
    expect(
      (saved as FileSystemFile<NoteFile>).data?.display()?.getMetadata()?.name,
      'Saved in background',
    );
    expect(bloc.editorController.saveCubit.state.isSaveDelayed, isFalse);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(minutes: 30));
  });

  testWidgets('embed can start full screen and be toggled off', (tester) async {
    await tester.pumpWidget(
      buildApp(embedFullScreen: EmbedFullScreen.startInLayout),
    );

    router.go('/embed');
    await pumpUntil(
      tester,
      () =>
          observer.lastDocumentBloc?.state is DocumentLoadSuccess &&
          observer
                  .lastDocumentBloc
                  ?.editorController
                  .saveCubit
                  .state
                  .fullScreen ==
              true,
      'full screen embed open',
    );
    expect(windowCubit.state.fullScreen, isFalse);
    expect(find.byType(PadAppBar), findsNothing);

    final viewportContext = find.byType(MainViewViewport).evaluate().single;
    FullScreenHandler(FullScreenTool()).onSelected(viewportContext);
    await tester.pump();

    expect(
      observer.lastDocumentBloc!.editorController.saveCubit.state.fullScreen,
      isFalse,
    );
    expect(find.byType(PadAppBar), findsOneWidget);
    expect(windowCubit.state.fullScreen, isFalse);

    router.go('/');
    await pumpUntil(
      tester,
      () => observer.documentBlocCloses == 1,
      'full screen embed close',
    );
  });

  testWidgets('closing a full screen note restores home and the next note', (
    tester,
  ) async {
    await openEditor(tester);
    final viewport = tester.element(find.byType(MainViewViewport));
    FullScreenHandler(FullScreenTool()).onSelected(viewport);
    await tester.pumpAndSettle();
    expect(windowCubit.state.fullScreen, isTrue);
    expect(find.byType(PadAppBar), findsNothing);

    router.pop();
    await tester.pumpAndSettle();
    expect(windowCubit.state.fullScreen, isFalse);

    await tester.tap(find.byKey(const ValueKey('open-document')));
    await pumpUntil(
      tester,
      () => find.byType(PadAppBar).evaluate().isNotEmpty,
      'reopened note app bar',
    );
    await tester.pumpAndSettle();
  });

  testWidgets('closing a note preserves an already full screen window', (
    tester,
  ) async {
    await windowCubit.changeFullScreen(true);
    await openEditor(tester);

    router.pop();
    await tester.pumpAndSettle();
    expect(windowCubit.state.fullScreen, isTrue);
  });

  testWidgets('normal embed can toggle native full screen', (tester) async {
    await tester.pumpWidget(buildApp());

    router.go('/embed');
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'normal embed open',
    );
    expect(
      observer.lastDocumentBloc!.editorController.saveCubit.state.fullScreen,
      isFalse,
    );

    final viewportContext = find.byType(MainViewViewport).evaluate().single;
    FullScreenHandler(FullScreenTool()).onSelected(viewportContext);
    await tester.pump();

    expect(windowCubit.state.fullScreen, isTrue);
    expect(find.byType(PadAppBar), findsNothing);

    router.go('/');
    await pumpUntil(
      tester,
      () => observer.documentBlocCloses == 1,
      'normal embed close',
    );
  });

  testWidgets('embed shows full screen menu item when toggling is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());

    router.go('/embed');
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'toggleable embed open',
    );

    await tester.tap(find.byTooltip('Actions').hitTestable().first);
    await tester.pumpAndSettle();
    final fullScreenItem = find.widgetWithText(MenuItemButton, 'Full Screen');
    expect(fullScreenItem, findsOneWidget);

    await tester.tap(fullScreenItem);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      observer.lastDocumentBloc!.editorController.saveCubit.state.fullScreen,
      isTrue,
    );
    expect(windowCubit.state.fullScreen, isTrue);

    router.go('/');
    await pumpUntil(
      tester,
      () => observer.documentBlocCloses == 1,
      'toggleable embed close',
    );
  });

  testWidgets('embed hides full screen menu item when toggling is disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(embedFullScreen: EmbedFullScreen.disabled),
    );

    router.go('/embed');
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'locked normal embed open',
    );

    await tester.tap(find.byTooltip('Actions').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MenuItemButton, 'Full Screen'), findsNothing);

    router.go('/');
    await pumpUntil(
      tester,
      () => observer.documentBlocCloses == 1,
      'locked normal embed close',
    );
  });

  testWidgets('locked full screen layout ignores toggles', (tester) async {
    await tester.pumpWidget(buildApp(embedFullScreen: EmbedFullScreen.forced));

    router.go('/embed');
    await pumpUntil(
      tester,
      () =>
          observer.lastDocumentBloc?.state is DocumentLoadSuccess &&
          observer
                  .lastDocumentBloc
                  ?.editorController
                  .saveCubit
                  .state
                  .fullScreen ==
              true,
      'locked full screen layout embed open',
    );
    expect(windowCubit.state.fullScreen, isFalse);
    expect(find.byType(PadAppBar), findsNothing);

    final viewportContext = find.byType(MainViewViewport).evaluate().single;
    FullScreenHandler(FullScreenTool()).onSelected(viewportContext);
    await tester.pump();

    expect(
      observer.lastDocumentBloc!.editorController.saveCubit.state.fullScreen,
      isTrue,
    );
    expect(find.byType(PadAppBar), findsNothing);
    expect(windowCubit.state.fullScreen, isFalse);

    router.go('/');
    await pumpUntil(
      tester,
      () => observer.documentBlocCloses == 1,
      'locked full screen layout embed close',
    );
  });

  testWidgets('embed file name stays separate from document metadata', (
    tester,
  ) async {
    final document = DocumentDefaults.createDocument(
      name: 'Stored document name',
      page: const DocumentPage(backgrounds: []),
    );
    await tester.pumpWidget(
      buildApp(embedDocument: document, embedFileName: 'Host file.bfly'),
    );

    router.go('/embed');
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'named embed open',
    );
    await tester.pumpAndSettle();

    final titleFinder = find.byWidgetPredicate(
      (widget) =>
          widget is TextFormField &&
          widget.controller?.text == 'Stored document name',
    );
    final title = tester.widget<TextFormField>(titleFinder);
    expect(title.controller?.text, 'Stored document name');
    final titleField = tester.widget<TextField>(
      find.descendant(of: titleFinder, matching: find.byType(TextField)),
    );
    expect(titleField.readOnly, isFalse);

    var state = observer.lastDocumentBloc!.state as DocumentLoadSuccess;
    expect(state.metadata.name, 'Stored document name');
    expect(
      observer.lastDocumentBloc!.editorController.saveCubit.state.location.path,
      'Host file.bfly',
    );
    expect(find.text('Host file.bfly'), findsOneWidget);

    await tester.enterText(titleFinder, 'Renamed metadata');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    state = observer.lastDocumentBloc!.state as DocumentLoadSuccess;
    expect(state.metadata.name, 'Renamed metadata');
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextFormField &&
            widget.controller?.text == 'Renamed metadata',
      ),
      findsOneWidget,
    );
    expect(
      observer.lastDocumentBloc!.editorController.saveCubit.state.location.path,
      'Host file.bfly',
    );
    expect(find.text('Host file.bfly'), findsOneWidget);

    await tester.tap(find.byTooltip('Actions'));
    await tester.pumpAndSettle();
    expect(find.text('Templates'), findsNothing);
    expect(find.text('Files'), findsNothing);
    expect(find.text('Recent files'), findsNothing);

    router.go('/');
    await pumpUntil(
      tester,
      () => observer.documentBlocCloses == 1,
      'named embed close',
    );
  });

  testWidgets('double tap shortcut does not draw with the pen tool', (
    tester,
  ) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        inputConfiguration: InputConfiguration(doubleTouchShortcut: 'undo'),
      ),
    );
    await tester.pumpWidget(buildApp());
    await tester.tap(find.byKey(const ValueKey('open-document')));
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'document open',
    );
    await tester.pumpAndSettle();

    final viewport = find.byType(MainViewViewport);
    final documentBloc = observer.lastDocumentBloc!;
    final editorController = documentBloc.editorController;
    await editorController.toolCubit.changeTool(
      editorController,
      documentBloc,
      index: 1,
      allowBake: false,
    );
    await tester.pumpAndSettle();
    final position = tester.getCenter(viewport);
    final firstTap = await tester.startGesture(
      position,
      pointer: 1,
      kind: PointerDeviceKind.touch,
    );
    await firstTap.up();
    await tester.pump(const Duration(milliseconds: 50));
    final secondTap = await tester.startGesture(
      position,
      pointer: 2,
      kind: PointerDeviceKind.touch,
    );
    await secondTap.up();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    final state = observer.lastDocumentBloc!.state as DocumentLoadSuccess;
    expect(state.page.content, isEmpty);
    expect(observer.events, isNot(contains('ElementsCreated')));

    final singleTap = await tester.startGesture(
      position + const Offset(30, 0),
      pointer: 3,
      kind: PointerDeviceKind.touch,
    );
    await singleTap.up();
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pumpAndSettle();

    final updatedState =
        observer.lastDocumentBloc!.state as DocumentLoadSuccess;
    expect(updatedState.page.content, hasLength(1));
    expect(observer.events, contains('ElementsCreated'));
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('releasing one touch pointer keeps the camera stable', (
    tester,
  ) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        flags: ['smoothNavigation'],
      ),
    );
    await tester.pumpWidget(buildApp());
    await tester.tap(find.byKey(const ValueKey('open-document')));
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'document open',
    );
    await tester.pumpAndSettle();

    final viewport = find.byType(MainViewViewport);
    final center = tester.getCenter(viewport);
    final firstFinger = await tester.startGesture(
      center - const Offset(30, 0),
      pointer: 1,
      kind: PointerDeviceKind.touch,
    );
    final secondFinger = await tester.startGesture(
      center + const Offset(30, 0),
      pointer: 2,
      kind: PointerDeviceKind.touch,
    );
    await tester.pump();
    await firstFinger.moveBy(const Offset(20, 10));
    await secondFinger.moveBy(const Offset(20, 10));
    await tester.pump();

    final transformCubit =
        observer.lastDocumentBloc!.editorController.transformCubit;
    final beforeRelease = transformCubit.state;
    await secondFinger.up();
    await tester.pump();
    final afterRelease = transformCubit.state;

    expect(afterRelease.position, beforeRelease.position);
    expect(afterRelease.size, beforeRelease.size);
    expect(afterRelease.friction, isNull);

    await firstFinger.up();
    await tester.pumpAndSettle();
  });

  for (final (kind, cancel) in [
    for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.stylus])
      for (final cancel in [false, true]) (kind, cancel),
  ]) {
    testWidgets(
      'single touch draws after temporary hand ($kind, cancel: $cancel)',
      (tester) async {
        when(() => settingsCubit.state).thenReturn(
          const ButterflySettings(
            defaultTemplate: 'default',
            penOnlyInput: false,
            flags: ['smoothNavigation'],
            inputConfiguration: InputConfiguration(
              firstPenButton: InputMapping(InputMapping.handToolValue),
            ),
          ),
        );
        await tester.pumpWidget(buildApp());
        await tester.tap(find.byKey(const ValueKey('open-document')));
        await pumpUntil(
          tester,
          () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
          'document open',
        );
        await tester.pumpAndSettle();

        final bloc = observer.lastDocumentBloc!;
        final controller = bloc.editorController;
        await controller.toolCubit.changeTool(
          controller,
          bloc,
          index: 1,
          allowBake: false,
        );
        await tester.pumpAndSettle();
        final center = tester.getCenter(find.byType(MainViewViewport));
        final beforeHand = controller.transformCubit.state;
        final handGesture = await tester.startGesture(
          center,
          pointer: 1,
          kind: kind,
          buttons: kind == PointerDeviceKind.mouse
              ? kMiddleMouseButton
              : kPrimaryStylusButton,
        );
        await tester.pump();
        expect(controller.toolCubit.getHandler(), isA<HandHandler>());
        await handGesture.moveBy(const Offset(30, 0));
        await handGesture.moveBy(const Offset(30, 0));
        if (cancel) {
          await handGesture.cancel();
        } else {
          await handGesture.up();
        }
        await tester.pumpAndSettle();

        final beforeStroke = controller.transformCubit.state;
        expect(beforeStroke.position, isNot(beforeHand.position));
        final stroke = await tester.startGesture(
          center,
          pointer: 2,
          kind: PointerDeviceKind.touch,
        );
        await stroke.moveBy(const Offset(30, 0));
        await stroke.moveBy(const Offset(30, 10));
        await stroke.up();
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 4));

        expect(controller.transformCubit.state.position, beforeStroke.position);
        expect(controller.transformCubit.state.size, beforeStroke.size);
        expect(controller.transformCubit.state.rotation, beforeStroke.rotation);
        expect((bloc.state as DocumentLoadSuccess).page.content, hasLength(1));
      },
    );
  }

  testWidgets('pinch zoom stays anchored to the stationary finger', (
    tester,
  ) async {
    when(() => settingsCubit.state).thenReturn(
      const ButterflySettings(
        defaultTemplate: 'default',
        flags: ['smoothNavigation'],
      ),
    );
    await tester.pumpWidget(buildApp());
    await tester.tap(find.byKey(const ValueKey('open-document')));
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'document open',
    );
    await tester.pumpAndSettle();

    final viewport = find.byType(MainViewViewport);
    final center = tester.getCenter(viewport);
    final viewportOrigin = tester.getTopLeft(viewport);
    final firstFinger = await tester.startGesture(
      center - const Offset(40, 0),
      pointer: 1,
      kind: PointerDeviceKind.touch,
    );
    final secondFingerPosition = center + const Offset(40, 0);
    final secondFinger = await tester.startGesture(
      secondFingerPosition,
      pointer: 2,
      kind: PointerDeviceKind.touch,
    );
    await tester.pump();

    // Cross the gesture slop before measuring the focal-point invariant.
    await firstFinger.moveBy(const Offset(-10, 0));
    await tester.pump();
    await firstFinger.moveBy(const Offset(-30, 0));
    await tester.pump();
    final transformCubit =
        observer.lastDocumentBloc!.editorController.transformCubit;
    final stationaryLocalPosition = secondFingerPosition - viewportOrigin;
    final documentPoint = transformCubit.state.localToGlobal(
      stationaryLocalPosition,
    );

    await firstFinger.moveBy(const Offset(-30, 0));
    await tester.pump();

    final restored = transformCubit.state.localToGlobal(
      stationaryLocalPosition,
    );
    expect(restored.dx, closeTo(documentPoint.dx, 1e-6));
    expect(restored.dy, closeTo(documentPoint.dy, 1e-6));

    await firstFinger.moveBy(const Offset(-30, 0));
    await tester.pump();

    final restoredAgain = transformCubit.state.localToGlobal(
      stationaryLocalPosition,
    );
    expect(restoredAgain.dx, closeTo(documentPoint.dx, 1e-6));
    expect(restoredAgain.dy, closeTo(documentPoint.dy, 1e-6));

    await firstFinger.up();
    await secondFinger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('hold shortcut resets when the key is released', (tester) async {
    when(() => settingsCubit.state).thenReturn(
      ButterflySettings(
        defaultTemplate: 'default',
        inputConfiguration: InputConfiguration(
          holdShortcuts: [
            HoldShortcut(
              keyId: LogicalKeyboardKey.digit1.keyId,
              mapping: const InputMapping(2),
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(buildApp());
    await tester.tap(find.byKey(const ValueKey('open-document')));
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'document open',
    );
    await tester.pumpAndSettle();

    final viewport = find.byType(MainViewViewport);
    final documentBloc = observer.lastDocumentBloc!;
    final editorController = documentBloc.editorController;
    await editorController.toolCubit.changeTool(
      editorController,
      documentBloc,
      index: 1,
      allowBake: false,
    );
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.digit1);
    final gesture = await tester.startGesture(
      tester.getCenter(viewport),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(editorController.toolCubit.state.index, 1);
    expect(editorController.toolCubit.state.temporaryIndex, 2);

    await gesture.up();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.digit1);
    await tester.pumpAndSettle();

    expect(editorController.toolCubit.state.index, 1);
    expect(editorController.toolCubit.state.temporaryHandler, isNull);
    expect(editorController.toolCubit.state.temporaryIndex, isNull);

    final nextGesture = await tester.startGesture(
      tester.getCenter(viewport),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(editorController.toolCubit.state.index, 1);
    expect(editorController.toolCubit.state.temporaryHandler, isNull);
    expect(editorController.toolCubit.state.temporaryIndex, isNull);

    await nextGesture.up();
    await tester.pumpAndSettle();

    expect(editorController.toolCubit.state.index, 1);
    expect(editorController.toolCubit.state.temporaryHandler, isNull);
    expect(editorController.toolCubit.state.temporaryIndex, isNull);
    final state = documentBloc.state as DocumentLoadSuccess;
    expect(state.page.content, hasLength(1));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.digit1);
    final heldGesture = await tester.startGesture(
      tester.getCenter(viewport),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(editorController.toolCubit.state.temporaryIndex, 2);

    await tester.sendKeyUpEvent(LogicalKeyboardKey.digit1);
    await tester.pump();
    expect(editorController.toolCubit.state.temporaryIndex, 2);
    expect(
      editorController.toolCubit.state.temporaryState,
      TemporaryState.removeAfterRelease,
    );

    await heldGesture.up();
    await tester.pumpAndSettle();
    expect(editorController.toolCubit.state.temporaryHandler, isNull);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('temporary release handler receives pointer up before removal', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.tap(find.byKey(const ValueKey('open-document')));
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'document open',
    );
    await tester.pumpAndSettle();

    final documentBloc = observer.lastDocumentBloc!;
    final editorController = documentBloc.editorController;
    final handler = _ReleaseTrackingHandler();
    editorController.toolCubit.setTemporaryTool(
      handler: handler,
      index: null,
      foregrounds: const [],
      toolbar: null,
      cursor: null,
      rendererStates: const {},
      temporaryState: TemporaryState.removeAfterRelease,
    );
    await tester.pump();

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(MainViewViewport)),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.up();
    await tester.pumpAndSettle();

    expect(handler.pointerUpCalled, isTrue);
    expect(editorController.toolCubit.state.temporaryHandler, isNull);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets(
    'Add dialog places a PDF on the first click with properties open',
    (tester) async {
      const filesChannel = MethodChannel('linwood.dev/lw_sysapi');
      final bytes = Uint8List.fromList([1, 2, 3]);
      final directory = Directory.systemTemp.createTempSync(
        'butterfly-pdf-test',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      final file = File('${directory.path}/sample.pdf')
        ..writeAsBytesSync(bytes);
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        filesChannel,
        (call) async => switch (call.method) {
          'pickFiles' => [
            {'name': 'sample.pdf', 'path': file.path},
          ],
          'readFile' => bytes,
          _ => null,
        },
      );
      addTearDown(() => messenger.setMockMethodCallHandler(filesChannel, null));

      final originalEngine = PdfrxEntryFunctions.instance;
      final engine = _PdfEngine();
      final pdf = _PdfDocument();
      final page = _PdfPage();
      PdfrxEntryFunctions.instance = engine;
      addTearDown(() => PdfrxEntryFunctions.instance = originalEngine);
      registerFallbackValue(Uint8List(0));
      when(() => engine.openData(any())).thenAnswer((_) async => pdf);
      when(() => pdf.pages).thenReturn([page]);
      when(() => pdf.dispose()).thenAnswer((_) async {});
      when(() => page.width).thenReturn(144);
      when(() => page.height).thenReturn(72);
      when(
        () => page.render(
          width: any(named: 'width'),
          height: any(named: 'height'),
          fullWidth: any(named: 'fullWidth'),
          fullHeight: any(named: 'fullHeight'),
        ),
      ).thenAnswer(
        (_) async =>
            PdfImage.createFromBgraData(Uint8List(8), width: 2, height: 1),
      );

      final editor = await openEditor(tester);
      final bloc = observer.lastDocumentBloc!;
      await tester.scrollUntilVisible(
        find.byKey(const ObjectKey('add-button')),
        200,
        scrollable: find.descendant(
          of: find.byType(EditToolbar),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.byTooltip('Add'));
      final importTile = find.descendant(
        of: find.byType(AddDialog),
        matching: find.widgetWithText(BoxTile, 'Import'),
      );
      await pumpUntil(
        tester,
        () => importTile.evaluate().isNotEmpty,
        'Add dialog import tile',
      );
      await tester.pumpAndSettle();
      editor.toolCubit.changeSelection(editor.toolCubit.state.handler.data);
      await tester.pumpAndSettle();
      expect(editor.toolCubit.state.selection, isNotNull);
      await tester.tap(importTile);
      final dialog = find.byType(ImportPagesDialog);
      await pumpUntil(
        tester,
        () => dialog.evaluate().isNotEmpty,
        'PDF import dialog',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Import'));
      await tester.pumpAndSettle();

      expect((bloc.state as DocumentLoadSuccess).page.content, isEmpty);
      expect(observer.events, isNot(contains('PagesAdded')));
      expect(editor.toolCubit.state.temporaryHandler, isA<ImportHandler>());
      when(() => settingsCubit.state).thenReturn(
        const ButterflySettings(
          defaultTemplate: 'default',
          inputConfiguration: InputConfiguration(leftMouse: InputMapping(1)),
        ),
      );
      final viewport = find.byType(MainViewViewport);
      final target = tester.getCenter(viewport);
      final position = editor.transformCubit.state.localToGlobal(
        target - tester.getTopLeft(viewport),
      );
      final click = await tester.startGesture(
        target,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      expect(editor.toolCubit.state.temporaryHandler, isA<ImportHandler>());
      await click.up();
      await pumpUntil(
        tester,
        () => (bloc.state as DocumentLoadSuccess).page.content.isNotEmpty,
        'PDF placed on canvas',
      );
      await pumpUntil(
        tester,
        () => editor.toolCubit.state.temporaryHandler == null,
        'PDF placement tool dismissed',
      );
      await pumpUntil(
        tester,
        () => editor.rendererCubit.renderers.whereType<PdfRenderer>().any(
          (renderer) => renderer.image != null,
        ),
        'PDF rendered on canvas',
      );

      final state = bloc.state as DocumentLoadSuccess;
      final element = state.page.content.single as PdfElement;
      expect(element.position, Point(position.dx, position.dy));
      expect(state.page.areas.single.position, element.position);
      expect(state.data.getAsset(Uri.parse(element.source).path), bytes);
      expect(editor.toolCubit.state.temporaryHandler, isNull);
      await tester.pump(const Duration(seconds: 4));
    },
  );

  testWidgets('select tool manipulates a ruler enabled after viewport build', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.tap(find.byKey(const ValueKey('open-document')));
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'document open',
    );
    await tester.pumpAndSettle();

    final documentBloc = observer.lastDocumentBloc!;
    final editorController = documentBloc.editorController;
    expect(editorController.toolCubit.state.handler, isA<SelectHandler>());
    documentBloc.add(ToolCreated(RulerTool(id: 'ruler')));
    await tester.pumpAndSettle();
    final rulerIndex =
        (documentBloc.state as DocumentLoadSuccess).info.tools.length - 1;
    await editorController.toolCubit.toggleHandler(
      editorController,
      documentBloc,
      rulerIndex,
    );
    await tester.pump();

    final viewport = find.byType(MainViewViewport);
    final gesture = await tester.startGesture(
      tester.getCenter(viewport),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(20, 10));
    await tester.pump();
    await gesture.moveBy(const Offset(30, 15));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    final ruler =
        editorController.toolCubit.state.toggleableHandlers[rulerIndex]
            as RulerHandler;
    expect(ruler.position, const Offset(50, 25));

    final rulerCenter = tester.getCenter(viewport) + ruler.position;
    final rotationGesture = await tester.startGesture(
      rulerCenter + const Offset(100, 0),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await rotationGesture.moveTo(rulerCenter + const Offset(0, 100));
    await tester.pump();
    await rotationGesture.up();
    await tester.pumpAndSettle();
    expect(ruler.rotation, closeTo(90, 0.1));
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('context menu key opens the active tool context menu', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.tap(find.byKey(const ValueKey('open-document')));
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'document open',
    );
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.contextMenu);
    await tester.pumpAndSettle();

    expect(find.byType(ContextMenu), findsOneWidget);

    await tester.sendKeyUpEvent(LogicalKeyboardKey.contextMenu);
  });

  testWidgets('mobile navigator dialogs receive the editor runtime cubits', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildApp());
    await tester.tap(find.byKey(const ValueKey('open-document')));
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'document open',
    );
    await tester.pumpAndSettle();

    for (final page in [
      'Waypoints',
      'Areas',
      'Layers',
      'Pages',
      'Components',
      'Files',
    ]) {
      await tester.tap(find.byTooltip('Actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(page));
      await tester.pumpAndSettle();

      expect(find.byType(DocumentNavigator), findsOneWidget, reason: page);
      expect(tester.takeException(), isNull, reason: page);

      await tester.tap(
        find.descendant(
          of: find.byType(DocumentNavigator),
          matching: find.byTooltip('Close'),
        ),
      );
      await tester.pumpAndSettle();
    }

    final documentBloc = observer.lastDocumentBloc!;
    expect(
      debugDocumentPagePreviewCacheRetainedCount(documentBloc),
      greaterThan(0),
    );
    router.go('/');
    await pumpUntil(
      tester,
      () => observer.documentBlocCloses == 1,
      'preview document close',
    );
    expect(debugDocumentPagePreviewCacheRetainedCount(documentBloc), 0);
  });

  testWidgets('full screen navigator menu opens the sidebar', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildApp());
    await tester.tap(find.byKey(const ValueKey('open-document')));
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'document open',
    );
    await windowCubit.changeFullScreen(true);
    await tester.pumpAndSettle();

    final editorController = observer.lastDocumentBloc!.editorController;
    expect(find.byType(PadAppBar), findsNothing);
    expect(find.byType(NavigatorView), findsNothing);

    for (final page in NavigatorPage.values) {
      await tester.tap(
        find
            .descendant(
              of: find.byType(MainPopupMenu),
              matching: find.byTooltip('Actions'),
            )
            .hitTestable()
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(
          MenuItemButton,
          page.getLocalizedName(tester.element(find.byType(ProjectPage))),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigatorView), findsOneWidget, reason: page.name);
      expect(find.byType(DocumentNavigator), findsOneWidget, reason: page.name);
      expect(find.byType(Dialog), findsNothing, reason: page.name);
      expect(
        editorController.viewCubit.state.navigatorPage,
        page,
        reason: page.name,
      );
      expect(
        editorController.viewCubit.state.navigatorEnabled,
        isTrue,
        reason: page.name,
      );
      expect(tester.takeException(), isNull, reason: page.name);
    }
  });

  testWidgets(
    'desktop navigator menu opens the sidebar when its rail is disabled',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      when(() => settingsCubit.state).thenReturn(
        const ButterflySettings(
          defaultTemplate: 'default',
          navigationRail: false,
        ),
      );

      await tester.pumpWidget(buildApp());
      await tester.tap(find.byKey(const ValueKey('open-document')));
      await pumpUntil(
        tester,
        () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
        'document open',
      );
      await tester.pumpAndSettle();

      final editorController = observer.lastDocumentBloc!.editorController;
      expect(find.byType(PadAppBar), findsOneWidget);
      expect(find.byType(NavigatorView), findsNothing);

      for (final page in NavigatorPage.values) {
        await tester.tap(
          find
              .descendant(
                of: find.byType(MainPopupMenu),
                matching: find.byTooltip('Actions'),
              )
              .hitTestable()
              .first,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(
            MenuItemButton,
            page.getLocalizedName(tester.element(find.byType(ProjectPage))),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NavigatorView), findsOneWidget, reason: page.name);
        expect(
          find.byType(DocumentNavigator),
          findsOneWidget,
          reason: page.name,
        );
        expect(find.byType(Dialog), findsNothing, reason: page.name);
        expect(
          editorController.viewCubit.state.navigatorPage,
          page,
          reason: page.name,
        );
        expect(
          editorController.viewCubit.state.navigatorEnabled,
          isTrue,
          reason: page.name,
        );
        expect(tester.takeException(), isNull, reason: page.name);
      }
    },
  );

  testWidgets('converted imported file starts unsaved', (tester) async {
    await tester.pumpWidget(buildApp());

    router.go('/import');
    await pumpUntil(
      tester,
      () =>
          find.byType(ProjectPage).evaluate().isNotEmpty &&
          observer.lastSaveCubit != null,
      'imported document open',
    );

    expect(observer.lastSaveCubit!.state.saved, SaveState.unsaved);

    router.go('/');
    await pumpUntil(
      tester,
      () =>
          find.byType(ProjectPage).evaluate().isEmpty &&
          find.byType(ProjectPage, skipOffstage: false).evaluate().isEmpty &&
          observer.documentBlocCloses == 1 &&
          observer.saveCubitCloses == 1,
      'imported document close',
    );
  });

  testWidgets('opening an archive saves its notes and returns home', (
    tester,
  ) async {
    final note = DocumentDefaults.createDocument(name: 'Sketch');
    final archive = Archive()
      ..addFile(ArchiveFile.bytes('sketch.bfly', note.exportAsBytes()));
    await tester.pumpWidget(
      buildApp(importData: ZipEncoder().encodeBytes(archive)),
    );
    router.go('/import');
    await tester.pump();
    await pumpUntil(
      tester,
      () => find.byType(ProjectPage, skipOffstage: false).evaluate().isEmpty,
      'return home after importing archive',
    );
    expect(observer.documentBlocCreates, 0);
    final file = await fileSystem.buildDocumentSystem().getAsset('sketch.bfly');
    expect((file as FileSystemFile<NoteFile>).data?.load()?.name, 'Sketch');
  });

  for (final confirm in [true, false]) {
    testWidgets('opening a pack returns home (confirm: $confirm)', (
      tester,
    ) async {
      final pack = DocumentDefaults.createPack().setName('Watercolors');
      await tester.pumpWidget(buildApp(importData: pack.toFile()));
      router.go('/import');
      await pumpUntil(
        tester,
        () => find.text('Watercolors').evaluate().isNotEmpty,
        'pack confirmation',
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(confirm ? 'Import' : 'Cancel'));
      await pumpUntil(
        tester,
        () => find.byType(ProjectPage).evaluate().isEmpty,
        'return home after pack confirmation',
      );
      expect(observer.documentBlocCreates, 0);
      final files = await tester.runAsync(
        () => fileSystem.buildPackSystem().getFiles(),
      );
      expect(
        files!.map((file) => file.data?.name),
        confirm ? ['Watercolors'] : isEmpty,
      );
    });
  }

  testWidgets('cancelling a newer document warning returns home', (
    tester,
  ) async {
    var document = DocumentDefaults.createDocument(
      name: 'Future document',
      page: const DocumentPage(backgrounds: []),
    );
    document = document.setMetadata(
      document.getMetadata()!.copyWith(fileVersion: kFileVersion + 1),
    );
    await tester.pumpWidget(buildApp(embedDocument: document));

    router.go('/import');
    await pumpUntil(
      tester,
      () => find.text('Breaking changes').evaluate().isNotEmpty,
      'newer file version warning',
    );

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      find.textContaining('The current file version is ${kFileVersion + 1}'),
      findsOneWidget,
    );

    await tester.tap(find.text('Cancel'));
    await pumpUntil(
      tester,
      () => find.byType(ProjectPage).evaluate().isEmpty,
      'return home after cancelling future document',
    );

    expect(observer.documentBlocCreates, 0);
    expect(find.byKey(const ValueKey('open-document')), findsOneWidget);
  });

  testWidgets('canceling a document password retry returns home', (
    tester,
  ) async {
    final document = DocumentDefaults.createDocument(
      name: 'Encrypted document',
      page: const DocumentPage(backgrounds: []),
    );
    final encrypted = document.changePassword('correct password').toFile();
    await tester.pumpWidget(buildApp(importData: encrypted));

    router.go('/import');
    await pumpUntil(
      tester,
      () => find.text('Encrypted').evaluate().isNotEmpty,
      'encrypted document password prompt',
    );

    await tester.enterText(find.byType(TextFormField), 'wrong password');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Open'));
    final retryDialog = find.widgetWithText(
      AlertDialog,
      'Incorrect password. Try again.',
    );
    await pumpUntil(
      tester,
      () => retryDialog.evaluate().isNotEmpty,
      'password retry prompt',
    );
    await tester.tap(
      find.descendant(of: retryDialog, matching: find.byType(TextButton)),
    );
    await pumpUntil(
      tester,
      () => find.byType(ProjectPage).evaluate().isEmpty,
      'return home after canceling the retry',
    );

    expect(observer.documentBlocCreates, 0);
    expect(find.byKey(const ValueKey('open-document')), findsOneWidget);
  });

  testWidgets('saved connection password opens without a prompt', (
    tester,
  ) async {
    const password = 'connection password';
    const remote = DavRemoteStorage(
      username: 'user',
      url: 'https://example.com/dav',
      extra: {connectionEncryptionEnabledKey: true},
    );
    final document = DocumentDefaults.createDocument(
      name: 'Connection encrypted document',
      page: const DocumentPage(backgrounds: []),
    );
    final encrypted = document.changePassword(password).toFile();
    when(() => settingsCubit.getRemote(any())).thenReturn(remote);
    await connectionEncryptionPasswordStorage.write(remote, password);
    addTearDown(() => connectionEncryptionPasswordStorage.delete(remote));

    await tester.pumpWidget(buildApp(importData: encrypted));
    router.go('/import');
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'connection encrypted document open',
    );

    expect(find.text('Encrypted'), findsNothing);
    final state = observer.lastDocumentBloc!.state as DocumentLoadSuccess;
    expect(state.metadata.name, 'Connection encrypted document');

    router.go('/');
    await pumpUntil(
      tester,
      () => observer.documentBlocCloses == 1,
      'connection encrypted document close',
    );
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('embed does not load or save persistent document state', (
    tester,
  ) async {
    final document = DocumentDefaults.createDocument(
      name: 'Embed lifecycle test',
      page: const DocumentPage(backgrounds: []),
    );
    final contentKey = documentStateContentKey(
      documentStateContentHash(document.exportAsBytes()),
    );
    final documentStateSystem = fileSystem.buildDocumentStateSystem();
    await documentStateSystem.initialize();
    await documentStateSystem.createFile(
      contentKey,
      const PersistedDocumentState(
        camera: PersistedCameraState(positionX: 100, positionY: 200, zoom: 3),
      ),
    );
    await tester.pumpWidget(buildApp(embedDocument: document));

    router.go('/embed');
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'embedded document open',
    );
    verifyNever(() => settingsCubit.changeLocaleTemporarily(any()));

    final editorController = observer.lastDocumentBloc!.editorController;
    expect(editorController.transformCubit.state.position, Offset.zero);
    expect(editorController.transformCubit.state.size, 1);
    editorController.transformCubit.teleport(const Offset(10, 20), 2);

    router.go('/');
    await pumpUntil(
      tester,
      () => observer.documentBlocCloses == 1,
      'embedded document close',
    );

    final stored = await documentStateSystem.getFile(contentKey);
    expect(stored?.camera.positionX, 100);
    expect(stored?.camera.positionY, 200);
    expect(stored?.camera.zoom, 3);
  });

  testWidgets('embed can replace a used document with a blank document', (
    tester,
  ) async {
    final usedDocument = DocumentDefaults.createDocument(name: 'Used document');
    await tester.pumpWidget(buildApp(embedDocument: usedDocument));

    router.go('/embed');
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'used embedded document open',
    );
    final previousBloc = observer.lastDocumentBloc!;
    expect(
      (previousBloc.state as DocumentLoadSuccess).data.getMetadata()?.name,
      'Used document',
    );

    router.go('/embed', extra: DocumentDefaults.createDocument());
    await pumpUntil(
      tester,
      () =>
          observer.documentBlocCreates == 2 &&
          observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'blank embedded document open',
    );

    expect(previousBloc.isClosed, isTrue);
    final state = observer.lastDocumentBloc!.state as DocumentLoadSuccess;
    expect(state.data.getMetadata()?.name, isEmpty);
    expect(state.page.content, isEmpty);
  });

  testWidgets('embed restores a view with replacement document data', (
    tester,
  ) async {
    final initialDocument = DocumentDefaults.createDocument(name: 'Initial');
    await tester.pumpWidget(buildApp(embedDocument: initialDocument));
    router.go('/embed');
    await pumpUntil(
      tester,
      () => observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'initial embedded document open',
    );

    final replacement = DocumentDefaults.createDocument(name: 'Replacement');
    router.go(
      '/embed',
      extra: EmbedDocumentData(
        replacement.exportAsBytes(),
        const EmbedViewState(x: 120, y: -45, zoom: 2, rotation: 0.5),
      ),
    );
    await pumpUntil(
      tester,
      () =>
          observer.documentBlocCreates == 2 &&
          observer.lastDocumentBloc?.state is DocumentLoadSuccess,
      'replacement embedded document open',
    );

    final bloc = observer.lastDocumentBloc!;
    expect(
      (bloc.state as DocumentLoadSuccess).data.getMetadata()?.name,
      'Replacement',
    );
    final camera = bloc.editorController.transformCubit.state;
    expect(camera.position, const Offset(120, -45));
    expect(camera.size, 2);
    expect(camera.rotation, closeTo(0.5, 0.000001));
  });
}

class _LifecycleObserver extends BlocObserver {
  int documentBlocCreates = 0;
  int documentBlocCloses = 0;
  int saveCubitCreates = 0;
  int saveCubitCloses = 0;
  DocumentBloc? lastDocumentBloc;
  DocumentSaveCubit? lastSaveCubit;
  final events = <String>[];

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    if (bloc is DocumentBloc) {
      documentBlocCreates++;
      lastDocumentBloc = bloc;
    } else if (bloc is DocumentSaveCubit) {
      saveCubitCreates++;
      lastSaveCubit = bloc;
    }
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    if (bloc is DocumentBloc) {
      documentBlocCloses++;
    } else if (bloc is DocumentSaveCubit) {
      saveCubitCloses++;
    }
    super.onClose(bloc);
  }

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    if (bloc is DocumentBloc) {
      events.add(event.runtimeType.toString());
    }
    super.onEvent(bloc, event);
  }
}
