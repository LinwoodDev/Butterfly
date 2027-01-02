import 'dart:math';

import 'package:archive/archive.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/dialogs/area/context.dart';
import 'package:butterfly/dialogs/export/batch.dart';
import 'package:butterfly/dialogs/packs/asset.dart';
import 'package:butterfly/dialogs/pages.dart' as pages_dialog;
import 'package:butterfly/helpers/rect.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/services/batch_export.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/views/navigator/pages.dart';
import 'package:butterfly/widgets/context_menu.dart';
import 'package:butterfly/widgets/document_page_preview.dart';
import 'package:butterfly/widgets/editable_list_tile.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/material_leap.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('page navigator path helpers', () {
    test('sorts folders first and optionally sorts pages by natural name', () {
      final pages = [
        ('dir/Zebra/B', '0.dir/Zebra/B'),
        ('dir/Page 10', '1.dir/Page 10'),
        ('dir/apple/A', '2.dir/apple/A'),
        ('dir/page 2', '3.dir/page 2'),
        ('dir/Zebra/C', '4.dir/Zebra/C'),
      ];
      expect(buildPageEntitiesForLocation(pages, 'dir').map((e) => e.name), [
        'apple',
        'Zebra',
        'Page 10',
        'page 2',
      ]);
      expect(
        buildPageEntitiesForLocation(
          pages,
          'dir',
          sortByName: true,
        ).map((e) => e.name),
        ['apple', 'Zebra', 'page 2', 'Page 10'],
      );
    });

    test('shows root untitled page', () {
      final pages = [('', '0.')];

      expect(buildPageEntitiesForLocation(pages, ''), [
        (path: '0.', name: '', isFile: true),
      ]);
    });

    test('shows nested page as file inside its folder', () {
      final pages = [('folder/page', '0.folder/page')];

      expect(buildPageEntitiesForLocation(pages, ''), [
        (path: 'folder', name: 'folder', isFile: false),
      ]);
      expect(buildPageEntitiesForLocation(pages, 'folder'), [
        (path: '0.folder/page', name: 'page', isFile: true),
      ]);
    });

    test('shows only the next folder level for deeper pages', () {
      final pages = [
        (
          'section/subsection/chapter/page',
          '0.section/subsection/chapter/page',
        ),
      ];

      expect(buildPageEntitiesForLocation(pages, 'section'), [
        (path: 'section/subsection', name: 'subsection', isFile: false),
      ]);
    });

    test('resolves leaf renames relative to the current folder', () {
      expect(resolvePageRename('', 'folder/page'), 'folder/page');
      expect(resolvePageRename('folder', 'renamed'), 'folder/renamed');
      expect(
        resolvePageRename('folder', 'subfolder/renamed'),
        'folder/subfolder/renamed',
      );
    });

    test('resolves absolute and parent renames out of the current folder', () {
      expect(resolvePageRename('folder/', '/renamed/'), 'renamed');
      expect(resolvePageRename('folder', '../renamed'), 'renamed');
      expect(
        resolvePageRename('section/subsection', '../renamed'),
        'section/renamed',
      );
      expect(
        resolvePageRename('section/subsection', '../../renamed'),
        'renamed',
      );
    });
  });

  group('navigator preview bounds', () {
    test('uses the initial area before the full page content', () {
      const initialArea = Area(
        name: 'Initial',
        width: 200,
        height: 100,
        position: Point(10, 20),
        isInitial: true,
      );
      const page = DocumentPage(areas: [initialArea]);

      expect(
        resolvePagePreviewBounds(page, [
          const Rect.fromLTWH(-500, -500, 1000, 1000),
        ]),
        initialArea.rect,
      );
    });

    test('an explicit area overrides the page initial area', () {
      const initialArea = Area(
        width: 200,
        height: 100,
        position: Point(10, 20),
        isInitial: true,
      );
      const selectedArea = Area(
        width: 80,
        height: 60,
        position: Point(300, 400),
      );
      const page = DocumentPage(areas: [initialArea, selectedArea]);

      expect(
        resolvePagePreviewBounds(page, const [], area: selectedArea),
        selectedArea.rect,
      );
    });

    test('fits all content when no initial area exists', () {
      const content = Rect.fromLTWH(-50, -25, 100, 50);
      final bounds = resolvePagePreviewBounds(const DocumentPage(), const [
        content,
      ]);

      expect(bounds.contains(content.topLeft), isTrue);
      expect(bounds.contains(content.bottomRight), isTrue);
      expect(bounds.width, greaterThan(content.width));
      expect(bounds.height, greaterThan(content.height));
    });
  });

  group('page selection parser', () {
    test('accepts individual pages and ranges', () {
      expect(pages_dialog.parsePageSelection('[2-4, 6]', 8), [1, 2, 3, 5]);
    });

    test('keeps document order and accepts reversed ranges', () {
      expect(pages_dialog.parsePageSelection('5-3, 2', 6), [1, 2, 3, 4]);
    });

    test('formats selected pages as compact ranges', () {
      expect(
        pages_dialog.formatPageSelection([0, 1, 2, 4, 6, 7]),
        '1-3, 5, 7-8',
      );
      expect(pages_dialog.formatPageSelection([3]), '4');
      expect(pages_dialog.formatPageSelection([]), '');
    });

    test('rejects out of bounds and malformed input', () {
      expect(pages_dialog.parsePageSelection('0, 2', 4), isNull);
      expect(pages_dialog.parsePageSelection('2-', 4), isNull);
      expect(pages_dialog.parsePageSelection('5', 4), isNull);
    });
  });

  Future<DocumentBloc> pumpPages(
    WidgetTester tester, {
    String lastName = 'Fifth',
    DocumentPage? livePage,
    DocumentPage? secondPage,
    Set<String> invisibleLayers = const {},
    bool duplicateNumber = false,
  }) async {
    final fileSystem = MockButterflyFileSystem();
    final settingsCubit = fileSystem.settingsCubit as MockSettingsCubit;
    when(() => settingsCubit.state)
        .thenReturn(const ButterflySettings(autosave: false));
    when(() => settingsCubit.stream).thenAnswer((_) => const Stream.empty());
    final editorController = EditorController(
      settingsCubit,
      TransformCubit(1),
      CameraViewport.unbaked(),
    );
    final windowCubit = WindowCubit(fullScreen: false);

    var data = NoteData(Archive());
    for (final name in ['First', 'Second', 'Third', 'Fourth', lastName]) {
      (data, _) = data.setPage(
        name == 'Second' && secondPage != null
            ? secondPage
            : DocumentPage(layers: [DocumentLayer(id: name)]),
        name,
      );
    }
    if (duplicateNumber) {
      data = data.setAsset(
        'BFLY/pages/1.Duplicate.json',
        data.getRawPage('1.Second')!,
      );
    }
    final activeId = data.getPages(true).last;
    final bloc = DocumentBloc(
      fileSystem,
      editorController,
      windowCubit,
      data,
      const AssetLocation(path: 'pages-test.bfly'),
      null,
      livePage ?? data.getPage(activeId),
      activeId,
      false,
      null,
      null,
      invisibleLayers,
    );
    addTearDown(() async {
      await bloc.close();
      await editorController.close();
      await windowCubit.close();
    });

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          RepositoryProvider<ButterflyFileSystem>.value(value: fileSystem),
          BlocProvider.value(value: bloc),
          BlocProvider<SettingsCubit>.value(value: settingsCubit),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            ...AppLocalizations.localizationsDelegates,
            LeapLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: SizedBox(width: 500, child: PagesView())),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return bloc;
  }

  testWidgets('ambiguous page numbers cannot enable deletion', (tester) async {
    await pumpPages(tester, duplicateNumber: true);
    await tester.tap(find.byTooltip('Pages'));
    await tester.pumpAndSettle();
    EditableListTile tile(String name) => tester.widget<EditableListTile>(
      find.widgetWithText(EditableListTile, name),
    );
    bool canDelete() =>
        tester
            .widget<IconButton>(
              find.byWidgetPredicate(
                (w) => w is IconButton && w.tooltip == 'Delete',
              ),
            )
            .onPressed !=
        null;

    tile('Second').actions!.whereType<MenuItemButton>().first.onPressed!();
    await tester.pumpAndSettle();
    final range = find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.labelText == 'Pages',
    );
    expect(tester.widget<TextField>(range).controller!.text, isEmpty);
    expect(tile('Second').selected, isTrue);
    expect(tile('Duplicate').selected, isFalse);
    for (final input in ['2', '1-3']) {
      await tester.enterText(range, input);
      await tester.pumpAndSettle();
      expect(canDelete(), isFalse);
      expect(tile('Second').selected, isFalse);
      expect(tile('Duplicate').selected, isFalse);
    }
    await tester.tap(find.text('Duplicate'));
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    expect(tile('Duplicate').selected, isTrue);
    expect(tile('Second').selected, isFalse);
    expect(canDelete(), isTrue);
    expect(tester.widget<TextField>(range).controller!.text, isEmpty);
  });

  testWidgets('duplicate numbers still allow individual destination IDs', (
    tester,
  ) async {
    final bloc = await pumpPages(tester, duplicateNumber: true);
    final data = bloc.state.data!;
    final result = showDialog<List<String>>(
      context: tester.element(find.byType(PagesView)),
      builder: (context) => pages_dialog.SelectPagesDialog(
        pages: data.getPagesWithNames(),
        pageIndices: data.getPageIndices(),
        initialSelected: const ['1.Second'],
      ),
    );
    await tester.pumpAndSettle();
    final range = find.descendant(
      of: find.byType(pages_dialog.SelectPagesDialog),
      matching: find.byType(TextField),
    );
    final submit = find.widgetWithText(ElevatedButton, 'Select');
    bool selected(String name) => tester
        .widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, name))
        .value!;
    expect(selected('Second'), isTrue);
    expect(selected('Duplicate'), isFalse);
    expect(tester.widget<TextField>(range).controller!.text, isEmpty);
    for (final input in ['2', '3-1']) {
      await tester.enterText(range, input);
      await tester.pumpAndSettle();
      expect(tester.widget<ElevatedButton>(submit).onPressed, isNull);
      expect(selected('Second'), isFalse);
      expect(selected('Duplicate'), isFalse);
    }
    final duplicate = find.widgetWithText(CheckboxListTile, 'Duplicate');
    await tester.ensureVisible(duplicate);
    await tester.tap(duplicate);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(await result, ['1.Duplicate']);
  });

  const area = Area(name: 'A4', width: 60, height: 60, position: Point(5, 6));
  List<ContextMenuEntry> areaMenu(WidgetTester tester, DocumentBloc bloc) {
    final context = tester.element(find.byType(PagesView));
    return buildAreaContextMenu(
      bloc,
      bloc.state as DocumentLoadSuccess,
      area,
      context.read<SettingsCubit>(),
      pop: false,
      includeRenameAndEnterArea: false,
      pageName: '1.Second',
    )(context);
  }

  Future<void> areaAction(
    WidgetTester tester,
    DocumentBloc bloc,
    String label,
  ) async {
    areaMenu(tester, bloc)
        .whereType<ContextMenuItem>()
        .singleWhere((item) => item.label == label)
        .onPressed!();
    await tester.pumpAndSettle();
  }

  testWidgets('offscreen area menus export the source page in every format', (
    tester,
  ) async {
    final bloc = await pumpPages(tester);
    final context = tester.element(find.byType(PagesView));
    final group = areaMenu(tester, bloc).whereType<ContextMenuGroup>().single;
    final formats = <ExportFormat>{};
    for (final item in group.children.whereType<MenuItemButton>()) {
      item.onPressed!();
      await tester.pump();
      final dialog = tester.widget<BatchExportDialog>(
        find.byType(BatchExportDialog),
      );
      formats.add(dialog.format);
      final exported = dialog.items!.single;
      expect(exported.page, '1.Second');
      expect(exported.options.x, area.position.x);
      expect(exported.options.y, area.position.y);
      expect(bloc.state.pageName, '4.Fifth');
      Navigator.of(context).pop();
      await tester.pumpAndSettle();
    }
    expect(formats, {ExportFormat.svg, ExportFormat.png, ExportFormat.pdf});
  });

  final inside = ShapeElement(
    id: 'inside',
    firstPosition: const Point(10, 10),
    secondPosition: const Point(20, 20),
  );
  final secondPage = DocumentPage(
    areas: const [area],
    layers: [
      DocumentLayer(
        id: 'ink',
        name: 'Ink',
        content: [
          inside,
          ShapeElement(
            id: 'outside',
            firstPosition: const Point(100, 100),
            secondPosition: const Point(120, 120),
          ),
        ],
      ),
      DocumentLayer(
        id: 'hidden',
        name: 'Hidden',
        content: [inside.copyWith(id: 'hidden-shape')],
      ),
      DocumentLayer(id: 'target', name: 'Target'),
    ],
  );

  testWidgets('area properties select the area on its own page', (
    tester,
  ) async {
    final bloc = await pumpPages(tester, secondPage: secondPage);
    final tools = bloc.editorController.toolCubit;
    tools.changeSelection(area);
    await areaAction(tester, bloc, 'Properties');
    expect(bloc.state.pageName, '1.Second');
    expect(
      tools.state.selection?.selected.single,
      same(bloc.state.page!.areas.single),
    );
    await areaAction(tester, bloc, 'Properties');
    expect(tools.state.selection, isNull);
  });

  testWidgets('a stale area menu does not switch pages or select later', (
    tester,
  ) async {
    final bloc = await pumpPages(tester);
    await areaAction(tester, bloc, 'Properties');
    expect(bloc.state.pageName, '4.Fifth');
    bloc.add(const PageChanged('1.Second'));
    await tester.pumpAndSettle();
    expect(bloc.state.pageName, '1.Second');
    expect(bloc.editorController.toolCubit.state.selection, isNull);
  });

  testWidgets(
    'offscreen collection and layer changes use visible area elements',
    (tester) async {
      final active = DocumentPage(
        areas: const [area],
        layers: [
          DocumentLayer(id: 'active', name: 'Active', content: [inside]),
        ],
      );
      final bloc = await pumpPages(
        tester,
        secondPage: secondPage,
        livePage: active,
        invisibleLayers: {'hidden'},
      );
      DocumentPage source() => bloc.state.data!.getPage('1.Second')!;
      final name = find.descendant(
        of: find.byType(NameDialog),
        matching: find.byType(TextFormField),
      );
      await areaAction(tester, bloc, 'Change collection');
      await tester.enterText(name, 'Selected');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Update'));
      await tester.pumpAndSettle();
      expect(
        source().content
            .where((e) => e.collection == 'Selected')
            .map((e) => e.id),
        ['inside'],
      );
      await areaAction(tester, bloc, 'Move to layer');
      expect(find.text('Active'), findsNothing);
      await tester.tap(find.text('Target'));
      await tester.pumpAndSettle();
      expect(source().layers.last.content.single.id, 'inside');
      expect(source().layers.first.content.single.id, 'outside');
      expect(source().layers[1].content.single.id, 'hidden-shape');
      await areaAction(tester, bloc, 'Move to layer');
      await tester.tap(find.text('Create layer'));
      await tester.pumpAndSettle();
      await tester.enterText(name, 'Other');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create'));
      await tester.pumpAndSettle();
      expect(source().layers.last.name, 'Other');
      expect(source().layers.last.content.single.id, 'inside');
      expect(bloc.state.pageName, '4.Fifth');
      expect(bloc.state.page, active);
    },
  );

  testWidgets('offscreen pack and delete actions preserve the active page', (
    tester,
  ) async {
    final bloc = await pumpPages(tester, secondPage: secondPage);
    await areaAction(tester, bloc, 'Add to pack');
    expect(find.byType(AssetDialog), findsOneWidget);
    expect(bloc.state.pageName, '4.Fifth');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await areaAction(tester, bloc, 'Delete');
    expect(bloc.state.data!.getPage('1.Second')!.areas, isEmpty);
    expect(bloc.state.pageName, '4.Fifth');
  });

  testWidgets(
    'ranges use visible document numbers and block invalid deletion',
    (tester) async {
      final bloc = await pumpPages(tester);
      bloc.add(PageRenamed('0.First', 'Books/One'));
      await tester.pumpAndSettle();
      bloc.add(PageRemoved('2.Third'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Pages'));
      await tester.tap(find.byTooltip('Sort by name'));
      await tester.pumpAndSettle();
      final tile = tester.widget<EditableListTile>(
        find.widgetWithText(EditableListTile, 'Second'),
      );
      final select = tile.actions!.whereType<MenuItemButton>().first;
      select.onPressed!();
      await tester.pumpAndSettle();
      final range = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == 'Pages',
      );
      expect(tester.widget<TextField>(range).controller!.text, '2');
      bool canDelete() =>
          tester
              .widget<IconButton>(
                find.byWidgetPredicate(
                  (w) => w is IconButton && w.tooltip == 'Delete',
                ),
              )
              .onPressed !=
          null;
      for (final invalid in ['29', '1', '2-4', '']) {
        await tester.enterText(range, invalid);
        await tester.pumpAndSettle();
        expect(canDelete(), isFalse);
        await tester.enterText(range, '4');
        await tester.pumpAndSettle();
        expect(canDelete(), isTrue);
        final selected = tester
            .widgetList<EditableListTile>(find.byType(EditableListTile))
            .where((tile) => tile.selected);
        expect(selected.single.initialValue, 'Fourth');
      }
    },
  );

  testWidgets(
    'area destinations preserve document numbers and reject invalid ranges',
    (tester) async {
      final bloc = await pumpPages(tester);
      bloc.add(const PageRemoved('2.Third'));
      await tester.pumpAndSettle();
      const area = Area(
        name: 'A4',
        width: 794,
        height: 1123,
        position: Point(0, 0),
      );
      final context = tester.element(find.byType(PagesView));
      final actions = buildAreaContextMenu(
        bloc,
        bloc.state as DocumentLoadSuccess,
        area,
        context.read<SettingsCubit>(),
        pop: false,
        pageName: '1.Second',
      )(context);
      final duplicate = actions.whereType<ContextMenuItem>().singleWhere(
        (action) => action.label == 'Duplicate',
      );
      duplicate.onPressed!();
      await tester.pumpAndSettle();
      final range = find.descendant(
        of: find.byType(pages_dialog.SelectPagesDialog),
        matching: find.byType(TextField),
      );
      bool canSubmit() =>
          tester
              .widget<ElevatedButton>(
                find.widgetWithText(ElevatedButton, 'Select'),
              )
              .onPressed !=
          null;
      expect(find.widgetWithText(CheckboxListTile, 'Second'), findsNothing);
      final fourth = find.widgetWithText(CheckboxListTile, 'Fourth');
      expect(
        tester.widget<CheckboxListTile>(fourth).subtitle,
        isA<Text>().having((text) => text.data, 'page', 'Page 4'),
      );
      await tester.tap(fourth);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(range).controller!.text, '4');
      for (final invalid in ['49', '2', '3', '1-4']) {
        await tester.enterText(range, invalid);
        await tester.pumpAndSettle();
        expect(canSubmit(), isFalse);
        expect(tester.widget<CheckboxListTile>(fourth).value, isFalse);
        await tester.enterText(range, '4');
        await tester.pumpAndSettle();
        expect(canSubmit(), isTrue);
        expect(tester.widget<CheckboxListTile>(fourth).value, isTrue);
      }
      await tester.tap(find.widgetWithText(ElevatedButton, 'Select'));
      await tester.pumpAndSettle();
      final data = bloc.state.data!;
      expect(data.getPage('3.Fourth')!.areas.single.name, 'A4');
      expect(data.getPage('1.Second')!.areas, isEmpty);
      expect(bloc.state.pageName, '4.Fifth');
    },
  );

  testWidgets('insert after keeps the selected folder and page order', (
    tester,
  ) async {
    final bloc = await pumpPages(tester, lastName: 'Books/One');
    await tester.tap(find.text('Books'));
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Insert after'));
    await tester.pumpAndSettle();
    final state = bloc.state as DocumentLoadSuccess;
    expect(state.data.getPages().last, 'Books/Page 6');
    expect(state.pageName, '5.Books/Page 6');
    expect(find.text('Page 6'), findsOneWidget);
  });

  testWidgets(
    'duplicating an active nested page keeps its live layers and folder',
    (tester) async {
      final bloc = await pumpPages(
        tester,
        lastName: 'Books/One',
        livePage: const DocumentPage(
          layers: [DocumentLayer(id: 'edited', name: 'Ink')],
        ),
        invisibleLayers: {'edited'},
      );
      await tester.tap(find.text('Books'));
      await tester.pump(kDoubleTapTimeout);
      await tester.pumpAndSettle();
      final tile = tester.widget<EditableListTile>(
        find.widgetWithText(EditableListTile, 'One'),
      );
      final duplicate = tile.actions!.whereType<MenuItemButton>().singleWhere(
        (action) => (action.child as Text).data == 'Duplicate',
      );
      duplicate.onPressed!();
      await tester.pumpAndSettle();
      final state = bloc.state as DocumentLoadSuccess;
      expect(state.data.getPages(), containsAll(['Books/One', 'Books/One 1']));
      final copied = state.page.layers.single;
      expect(copied.name, 'Ink');
      expect(copied.id, isNot('edited'));
      expect(state.isLayerVisible(copied.id), isFalse);
      bloc.add(LayerVisibilityChanged(copied.id!, true));
      await tester.pumpAndSettle();
      expect(
        (bloc.state as DocumentLoadSuccess).isLayerVisible('edited'),
        isFalse,
      );
    },
  );

  testWidgets('a folder matching the active page ID stays independent', (
    tester,
  ) async {
    final bloc = await pumpPages(tester);
    final state = bloc.state as DocumentLoadSuccess;
    final folder = state.pageName;
    bloc.add(PageRenamed(state.data.getPages(true).first, '$folder/Child'));
    await tester.pumpAndSettle();

    final tiles = tester.widgetList<EditableListTile>(
      find.byType(EditableListTile),
    );
    expect(
      tiles.singleWhere((tile) => tile.initialValue == folder).selected,
      isFalse,
    );
    await tester.tap(find.text(folder));
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    expect(find.text('Child'), findsOneWidget);
    expect(bloc.state.pageName, state.pageName);
  });

  testWidgets('sorting by name leaves manual page order intact', (
    tester,
  ) async {
    final bloc = await pumpPages(tester);
    final original = bloc.state.data!.getPages();
    final toggle = find.byTooltip('Sort by name');
    double top(String name) => tester.getTopLeft(find.text(name)).dy;

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(top('Fifth'), lessThan(top('First')));
    expect(find.byType(ReorderableDragStartListener), findsNothing);
    expect(bloc.state.data!.getPages(), original);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(top('First'), lessThan(top('Fifth')));
    expect(find.byType(ReorderableDragStartListener), findsWidgets);
  });

  testWidgets('dragging pages updates document and visible order', (
    tester,
  ) async {
    final bloc = await pumpPages(tester);
    final initial = bloc.state as DocumentLoadSuccess;
    final firstPath = initial.data.getPages(true).first;
    final activePath = initial.pageName;

    double verticalPosition(String path) =>
        tester.getTopLeft(find.byKey(ValueKey(path)).first).dy;
    final firstHandle = find.descendant(
      of: find.byKey(ValueKey(firstPath)),
      matching: find.byType(ReorderableDragStartListener),
    );
    final gesture = await tester.startGesture(tester.getCenter(firstHandle));
    await gesture.moveTo(
      tester.getRect(find.byKey(ValueKey(activePath)).first).bottomCenter -
          const Offset(0, 1),
      timeStamp: const Duration(seconds: 1),
    );
    await gesture.up();
    await tester.pumpAndSettle();

    final state = bloc.state as DocumentLoadSuccess;
    expect(state.data.getPages(), [
      'Second',
      'Third',
      'Fourth',
      'First',
      'Fifth',
    ]);
    final paths = state.data.getPages(true);
    expect(verticalPosition(paths[0]), lessThan(verticalPosition(paths[1])));
    expect(verticalPosition(paths[1]), lessThan(verticalPosition(paths[2])));
    expect(verticalPosition(paths[2]), lessThan(verticalPosition(paths[3])));
  });
}
