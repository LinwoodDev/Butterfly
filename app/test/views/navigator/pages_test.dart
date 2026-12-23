import 'dart:math';

import 'package:archive/archive.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/dialogs/pages.dart' as pages_dialog;
import 'package:butterfly/helpers/rect.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/views/navigator/pages.dart';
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
    List<String> names = const ['First', 'Second', 'Third', 'Fourth', 'Fifth'],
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
    for (final name in names) {
      (data, _) = data.setPage(
        DocumentPage(layers: [DocumentLayer(id: name)]),
        name,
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
      data.getPage(activeId),
      activeId,
    );
    addTearDown(() async {
      await bloc.close();
      await editorController.close();
      await windowCubit.close();
    });

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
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

  testWidgets('dragging folders saves their order without moving pages', (
    tester,
  ) async {
    final bloc = await pumpPages(
      tester,
      names: ['A/Sub/Child', 'B/Child', 'C/Child', 'Root', 'A/Active'],
    );
    final original = bloc.state.data!.getPages();
    Finder folder(String name) => find.byKey(ValueKey((folder: name))).first;
    double top(String name) => tester.getTopLeft(folder(name)).dy;
    final handle = find.descendant(
      of: folder('A'),
      matching: find.byType(ReorderableDragStartListener),
    );
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await gesture.moveTo(
      tester.getRect(folder('C')).bottomCenter - const Offset(0, 1),
      timeStamp: const Duration(seconds: 1),
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(top('B'), lessThan(top('A')));
    expect(top('A'), lessThan(top('C')));
    final saved = await tester.runAsync(() => bloc.state.saveBytes());
    final reopened = NoteData.fromData(saved!);
    expect(reopened.getPages(), original);
    expect(reopened.getPages(true), [
      '1.A/0.Sub/0.Child',
      '0.B/1.Child',
      '2.C/2.Child',
      '3.Root',
      '1.A/4.Active',
    ]);
    expect(bloc.state.pageName, '1.A/4.Active');

    await tester.tap(find.byTooltip('Sort by name'));
    await tester.pumpAndSettle();
    expect(top('A'), lessThan(top('B')));
    await tester.tap(find.byTooltip('Sort by name'));
    await tester.pumpAndSettle();
    expect(top('B'), lessThan(top('A')));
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
