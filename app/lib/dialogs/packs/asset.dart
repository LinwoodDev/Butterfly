import 'dart:typed_data';

import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/renderers/renderer.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/l10n/leap_localizations.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../bloc/document_bloc.dart';
import 'pack.dart';

class AssetDialog extends StatefulWidget {
  final PackAssetLocation? value;
  final String initialName;
  final PackFileSystem packSystem;

  const AssetDialog({
    super.key,
    required this.packSystem,
    this.value,
    this.initialName = '',
  });

  @override
  State<AssetDialog> createState() => _AssetDialogState();
}

class _AssetDialogState extends State<AssetDialog> {
  late final ButterflyFileSystem _fileSystem;
  late final PackFileSystem _packSystem;
  late Future<List<FileSystemFile<NoteData>>> _packsFuture;
  late String _name;
  String? _pack;

  @override
  void initState() {
    super.initState();
    _fileSystem = context.read<ButterflyFileSystem>();
    _packSystem = widget.packSystem;
    _packsFuture = _getPacks();
    _pack = widget.value?.namespace;
    _name = widget.value?.key ?? widget.initialName;
  }

  Future<List<FileSystemFile<NoteData>>> _getPacks() =>
      _packSystem.initialize().then((_) => _packSystem.getFiles());

  Future<void> _createPack() async {
    final pack = await showDialog<NoteData>(
      context: context,
      builder: (context) => const PackDialog(),
    );
    if (pack == null) return;
    final createdPath = await _fileSystem.createPack(
      pack,
      storage: _packSystem.storage,
    );
    final packs = await _packSystem.getFiles();
    if (!mounted) return;
    setState(() {
      _pack = createdPath;
      _packsFuture = Future.value(packs);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FileSystemFile<NoteData>>>(
      future: _packsFuture,
      builder: (context, snapshot) => BlocBuilder<DocumentBloc, DocumentState>(
        buildWhen: (previous, current) => previous.data != current.data,
        builder: (context, state) {
          if (state is! DocumentLoaded) return const SizedBox();
          final packs = snapshot.data ?? <FileSystemFile<NoteData>>[];
          _pack ??= packs.firstOrNull?.path;
          return AlertDialog(
            title: Text(
              widget.value == null
                  ? AppLocalizations.of(context).addAsset
                  : AppLocalizations.of(context).editAsset,
            ),
            scrollable: true,
            content: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .stretch,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: DropdownMenu<String>(
                        label: Text(AppLocalizations.of(context).pack),
                        key: UniqueKey(),
                        dropdownMenuEntries: packs.map((e) {
                          return DropdownMenuEntry<String>(
                            value: e.path,
                            label: getPackDisplayName(
                              e.data!,
                              e.pathWithoutLeadingSlash,
                            ),
                          );
                        }).toList(),
                        onSelected: (value) => _pack = value,
                        initialSelection: _pack,
                        expandedInsets: const EdgeInsets.all(0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const PhosphorIcon(PhosphorIconsLight.plusCircle),
                      onPressed: _createPack,
                      tooltip: AppLocalizations.of(context).createPack,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  decoration: InputDecoration(
                    labelText: LeapLocalizations.of(context).name,
                    filled: true,
                  ),
                  initialValue: _name,
                  onChanged: (value) => _name = value,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(
                  MaterialLocalizations.of(context).cancelButtonLabel,
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (_pack == null) return;
                  Navigator.of(context).pop(PackAssetLocation(_pack!, _name));
                },
                child: Text(MaterialLocalizations.of(context).okButtonLabel),
              ),
            ],
          );
        },
      ),
    );
  }
}

Future<void> addToPack(
  BuildContext context,
  DocumentBloc bloc,
  DocumentLoadSuccess state,
  SettingsCubit settingsCubit,
  List<Renderer<PadElement>> selection,
  Rect rect,
) async {
  final fileSystem = context.read<ButterflyFileSystem>();
  final packSystem = fileSystem.buildDefaultPackSystem();
  final result = await showDialog<PackAssetLocation>(
    context: context,
    builder: (context) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: settingsCubit),
        BlocProvider.value(value: bloc),
      ],
      child: AssetDialog(packSystem: packSystem),
    ),
  );
  if (result == null || bloc.isClosed) return;
  final component = await buildPackComponent(bloc, state, selection, rect);
  if (bloc.isClosed) return;
  await fileSystem.updatePack(
    result,
    (pack) => pack.setComponent(result.key, component),
    system: packSystem,
  );
}

Future<ButterflyComponent> buildPackComponent(
  DocumentBloc bloc,
  DocumentLoadSuccess state,
  List<Renderer<PadElement>> selection,
  Rect rect,
) async {
  // Render exactly the elements that will be stored in the component.
  final renderers = [
    for (final selected in selection)
      if (state.isLayerVisible(selected.layer))
        Renderer.fromInstance(selected.element, selected.layer),
  ];
  try {
    await Future.wait(
      renderers.map(
        (renderer) async => renderer.setup(
          bloc.transformCubit,
          state.data,
          state.assetService,
          state.page,
        ),
      ),
    );
    final screenshot = await bloc.editorController.rendererCubit.render(
      bloc.editorController,
      state.data,
      state.page,
      state.info,
      ImageExportOptions(
        width: rect.width,
        height: rect.height,
        renderBackground: false,
        x: rect.left,
        y: rect.top,
        quality: kThumbnailWidth / rect.width,
      ),
      cameraViewport: CameraViewport.unbaked(unbakedElements: renderers),
      docState: state,
    );
    final transformed = <PadElement>[];
    for (final renderer in renderers) {
      final moved = renderer.transform(position: -rect.center, relative: true);
      transformed.add((moved ?? renderer).element);
      if (!identical(moved, renderer)) moved?.dispose();
    }
    return ButterflyComponent(
      elements: transformed,
      thumbnail: screenshot == null ? null : Uint8List.sublistView(screenshot),
    );
  } finally {
    for (final renderer in renderers) {
      renderer.dispose();
    }
  }
}
