import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/dialogs/layers.dart';
import 'package:butterfly/dialogs/pages.dart';
import 'package:butterfly/helpers/rect.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly/services/batch_export.dart' show ExportFormat;
import 'package:butterfly/widgets/context_menu.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:material_leap/material_leap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../export/batch.dart';
import '../packs/asset.dart';
import '../../handlers/handler.dart' show editPdfPage;

ContextMenuBuilder buildAreaContextMenu(
  DocumentBloc bloc,
  DocumentLoadSuccess state,
  Area area,
  SettingsCubit settingsCubit, {
  bool pop = true,
  bool includeRenameAndEnterArea = true,
  String? pageName,
}) => (context) {
  final areaPageName = pageName ?? state.pageName;
  final isCurrentPage = areaPageName == state.pageName;
  final pdf = isCurrentPage
      ? state.page.layers
            .where((l) => state.isLayerVisible(l.id))
            .expand((l) => l.content)
            .whereType<PdfElement>()
            .where(
              (e) =>
                  e.position == area.position &&
                  e.width == area.width &&
                  e.height == area.height &&
                  e.id != null,
            )
            .singleOrNull
      : null;
  return [
    if (pdf != null && bloc.embedding?.editable != false)
      ContextMenuItem(
        icon: const PhosphorIcon(PhosphorIconsLight.filePdf),
        label: AppLocalizations.of(context).editPdfPage,
        onPressed: () {
          if (pop) Navigator.of(context).pop();
          editPdfPage(context, bloc, pdf);
        },
      ),
    if (includeRenameAndEnterArea && isCurrentPage) ...[
      ContextMenuItem(
        icon: const PhosphorIcon(PhosphorIconsLight.textT, textDirection: .ltr),
        label: AppLocalizations.of(context).rename,
        onPressed: () async {
          if (pop) Navigator.of(context).pop();
          final name = await showDialog<String>(
            context: context,
            builder: (context) => NameDialog(
              value: area.name,
              validator: defaultNameValidator(
                context,
                state.page.getAreaNames().toList(),
              ),
              button: AppLocalizations.of(context).rename,
            ),
          );
          if (name == null) return;
          bloc.add(
            AreaChanged(
              area.name,
              area.copyWith(name: name),
              false,
              areaPageName,
            ),
          );
        },
      ),
      ContextMenuItem(
        icon: area.name == state.currentAreaName
            ? const PhosphorIcon(PhosphorIconsLight.signOut)
            : const PhosphorIcon(PhosphorIconsLight.signIn),
        label: area.name == state.currentAreaName
            ? AppLocalizations.of(context).exitArea
            : AppLocalizations.of(context).enterArea,
        onPressed: () {
          if (pop) Navigator.of(context).pop();
          bloc.add(
            CurrentAreaChanged(
              area.name == state.currentAreaName ? '' : area.name,
              pageName: areaPageName,
            ),
          );
        },
      ),
    ],
    ContextMenuItem(
      icon: const PhosphorIcon(PhosphorIconsLight.copySimple),
      label: AppLocalizations.of(context).duplicate,
      onPressed: () async {
        final selectedPages = await showDialog<List<String>>(
          context: context,
          builder: (context) => SelectPagesDialog(
            pages: state.data
                .getPagesWithNames()
                .where((e) => e.$2 != areaPageName)
                .toList(),
            pageIndices: state.data.getPageIndices(),
          ),
        );
        if (selectedPages == null) return;
        if (!context.mounted) return;
        if (pop) Navigator.of(context).pop();
        bloc.add(AreasDuplicated(area, selectedPages));
      },
    ),
    ContextMenuItem(
      icon: const PhosphorIcon(PhosphorIconsLight.trash),
      label: AppLocalizations.of(context).delete,
      onPressed: () {
        if (pop) Navigator.of(context).pop();
        bloc.add(
          AreasRemoved([AreaPreset(page: areaPageName, name: area.name)]),
        );
      },
    ),
    ContextMenuItem(
      onPressed: () {
        if (pop) Navigator.of(context).pop(true);
        bloc.showAreaProperties(areaPageName, area.name);
      },
      icon: const PhosphorIcon(PhosphorIconsLight.faders),
      label: AppLocalizations.of(context).properties,
    ),
    ...buildGeneralAreaContextMenu(
      bloc,
      state,
      area,
      settingsCubit,
      pageName: areaPageName,
      pop: pop,
    )(context),
  ];
};

ContextMenuGroup _areaExportMenu(
  BuildContext context,
  DocumentBloc bloc,
  Area area,
  String pageName, {
  required bool pop,
}) {
  final loc = AppLocalizations.of(context);
  final preset = AreaPreset(page: pageName, area: area, name: area.name);
  MenuItemButton item(ExportFormat format, IconData icon, String label) =>
      MenuItemButton(
        leadingIcon: PhosphorIcon(icon, textDirection: .ltr),
        onPressed: () {
          if (pop) Navigator.of(context).pop();
          showExportDialog(
            context,
            bloc: bloc,
            format: format,
            areas: [preset],
          );
        },
        child: Text(label),
      );
  return ContextMenuGroup(
    icon: const PhosphorIcon(PhosphorIconsLight.export),
    label: loc.export,
    children: [
      item(.svg, PhosphorIconsLight.fileSvg, loc.svg),
      item(.png, PhosphorIconsLight.fileImage, loc.image),
      item(.pdf, PhosphorIconsLight.filePdf, loc.pdf),
    ],
  );
}

ContextMenuBuilder buildGeneralAreaContextMenu(
  DocumentBloc bloc,
  DocumentLoadSuccess state,
  Area area,
  SettingsCubit settingsCubit, {
  List<Renderer<PadElement>>? selection,
  String? pageName,
  bool pop = true,
}) => (context) {
  final areaPageName = pageName ?? state.pageName;

  // The navigator builds a menu for every area. Only load another page's
  // renderers when the user chooses an action that needs its elements.
  VoidCallback withSelection(
    Future<void> Function(
      DocumentLoadSuccess source,
      List<Renderer<PadElement>> renderers,
    )
    action,
  ) => () async {
    if (!context.mounted || bloc.isClosed) return;
    if (selection != null) return action(state, selection);
    final current = bloc.state;
    if (current is! DocumentLoadSuccess) return;
    final isCurrent = current.pageName == areaPageName;
    final page = isCurrent ? current.page : current.data.getPage(areaPageName);
    if (page == null || !page.areas.contains(area)) return;
    final source = isCurrent
        ? current
        : current.copyWith(page: page, pageName: areaPageName);
    final temporary = isCurrent ? null : await bloc.createPageRenderers(source);
    try {
      if (!context.mounted || bloc.isClosed) return;
      final renderers =
          temporary ?? bloc.editorController.rendererCubit.renderers;
      await action(source, [
        for (final renderer in renderers)
          if (renderer.area == area && source.isLayerVisible(renderer.layer))
            renderer,
      ]);
    } finally {
      if (temporary != null) {
        for (final renderer in temporary) {
          renderer.dispose();
        }
      }
    }
  };

  return [
    ContextMenuItem(
      onPressed: withSelection((source, renderers) async {
        if (pop) Navigator.of(context).pop(true);
        final result = await showDialog<String>(
          builder: (context) =>
              NameDialog(button: AppLocalizations.of(context).update),
          context: context,
        );
        if (result == null || bloc.isClosed) return;
        bloc.add(
          ElementsCollectionChanged(
            renderers.map((e) => e.element.id).nonNulls.toList(),
            result,
            pageName: source.pageName,
          ),
        );
      }),
      icon: const PhosphorIcon(PhosphorIconsLight.folder, textDirection: .ltr),
      label: AppLocalizations.of(context).changeCollection,
    ),
    ContextMenuItem(
      onPressed: withSelection((source, renderers) async {
        if (pop) Navigator.of(context).pop(true);
        await showDialog<void>(
          builder: (context) => BlocProvider.value(
            value: bloc,
            child: MoveToLayerDialog(
              sourceState: source,
              elementIds: renderers.map((e) => e.element.id).nonNulls.toList(),
            ),
          ),
          context: context,
        );
      }),
      icon: const PhosphorIcon(PhosphorIconsLight.stack),
      label: AppLocalizations.of(context).moveToLayer,
    ),
    _areaExportMenu(context, bloc, area, areaPageName, pop: pop),
    ContextMenuItem(
      icon: const PhosphorIcon(PhosphorIconsLight.plusCircle),
      label: AppLocalizations.of(context).addToPack,
      onPressed: withSelection((source, renderers) async {
        if (pop) Navigator.of(context).pop();
        await addToPack(
          context,
          bloc,
          source,
          settingsCubit,
          renderers,
          area.rect,
        );
      }),
    ),
  ];
};
