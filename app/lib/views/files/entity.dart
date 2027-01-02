import 'dart:typed_data';

import 'package:butterfly/api/document_move.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/api/reveal.dart';
import 'package:butterfly/api/save.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/dialogs/file_system/move.dart';
import 'package:butterfly/services/logger.dart';
import 'package:butterfly/services/sync.dart';
import 'package:butterfly/views/files/grid.dart';
import 'package:butterfly/views/files/list.dart';
import 'package:butterfly/visualizer/asset.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/material_leap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:popover/popover.dart';

class FileEntityItem extends StatefulWidget {
  final FileSystemEntity<NoteFile> entity;
  final bool active, collapsed, gridView;
  final bool? selected;
  final VoidCallback onTap, onReload;
  final VoidCallback? onPreview;
  final Future<NoteFile?> Function(bool Function() isCurrent)? loadDetails;
  final ValueChanged<bool> onSelected;
  final ValueChanged<FileSystemEntity<NoteFile>?> onChanged;
  final bool isMobile;

  const FileEntityItem({
    super.key,
    required this.entity,
    this.selected = false,
    this.active = false,
    this.collapsed = false,
    this.gridView = false,
    required this.isMobile,
    required this.onTap,
    required this.onReload,
    required this.onSelected,
    required this.onChanged,
    this.onPreview,
    this.loadDetails,
  });

  @override
  State<FileEntityItem> createState() => _FileEntityItemState();
}

void deleteEntities({
  required BuildContext context,
  required bool isMobile,
  required DocumentFileSystem documentSystem,
  required Set<String> entities,
  required ValueChanged<Set<String>> onDelete,
}) {
  final paths = entities.toSet();
  final colorScheme = ColorScheme.of(context);
  showPopover(
    backgroundColor: colorScheme.surface,
    context: context,
    direction: isMobile ? PopoverDirection.top : PopoverDirection.right,
    radius: 16,
    width: 180,
    arrowHeight: 15,
    arrowWidth: 20,
    bodyBuilder: (ctx) => Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: .min,
        mainAxisAlignment: .center,
        children: [
          Text(AppLocalizations.of(context).areYouSure, textAlign: .center),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: .spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                },
                child: const PhosphorIcon(PhosphorIconsLight.x),
              ),
              FilledButton(
                onPressed: () async {
                  final settingsCubit = context.read<SettingsCubit>();
                  Navigator.of(ctx).pop();
                  for (final entity in paths) {
                    await documentSystem.deleteAsset(entity);
                    await settingsCubit.removeAssetReferences(
                      AssetLocation(
                        path: entity,
                        remote: documentSystem.storage?.identifier ?? '',
                      ),
                    );
                  }
                  onDelete(paths);
                },
                child: const PhosphorIcon(
                  PhosphorIconsLight.check,
                  textDirection: .ltr,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _FileEntityItemState extends State<FileEntityItem>
    with AutomaticKeepAliveClientMixin<FileEntityItem> {
  final TextEditingController _nameController = .new();
  bool _editable = false;
  bool _renaming = false;
  Future<_FileDetails?>? _details;

  @override
  bool get wantKeepAlive => _editable;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  @override
  void didUpdateWidget(covariant FileEntityItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.entity, widget.entity) ||
        (oldWidget.loadDetails == null) != (widget.loadDetails == null)) {
      _loadDetails();
    }
  }

  void _loadDetails() {
    final load = widget.loadDetails;
    _details = load == null ? null : _readDetails(load);
  }

  Future<_FileDetails?> _readDetails(
    Future<NoteFile?> Function(bool Function()) load,
  ) async {
    final entity = widget.entity;
    final remote = context.read<SettingsCubit>().getRemote(entity.remote);
    bool isCurrent() =>
        mounted &&
        identical(widget.entity, entity) &&
        widget.loadDetails != null;
    final data = await load(isCurrent);
    return isCurrent() ? _getFileDetails(data, remote, true) : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final details = _details;
    if (details == null) return _buildItem(context);
    return FutureBuilder<_FileDetails?>(
      future: details,
      builder: (context, snapshot) => _buildItem(
        context,
        snapshot.connectionState == ConnectionState.done ? snapshot.data : null,
      ),
    );
  }

  Widget _buildItem(BuildContext context, [_FileDetails? details]) {
    final fileSystem = context.read<ButterflyFileSystem>();
    final remote = fileSystem.settingsCubit.getRemote(
      widget.entity.location.remote,
    );
    final documentSystem = fileSystem.buildDocumentSystem(remote);
    FileMetadata? metadata;
    Uint8List? thumbnail;
    String? modifiedText, createdText;
    PhosphorIconData icon = PhosphorIconsLight.folder;
    final entity = widget.entity;
    try {
      if (entity is FileSystemFile<NoteFile>) {
        details ??= _getFileDetails(
          entity.data,
          remote,
          context.read<SettingsCubit>().state.showThumbnails,
        );
        icon = details?.locked == true
            ? PhosphorIconsLight.lock
            : entity.location.fileType.icon();
        thumbnail = details?.thumbnail;
        metadata = details?.metadata;
        final locale = Localizations.localeOf(context).languageCode;
        final dateFormatter = DateFormat.yMd(locale);
        final timeFormatter = DateFormat.Hm(locale);
        final updatedAt = metadata?.updatedAt ?? entity.lastModified;
        modifiedText = updatedAt != null
            ? '${dateFormatter.format(updatedAt)} ${timeFormatter.format(updatedAt)}'
            : null;
        createdText = metadata?.createdAt != null
            ? '${dateFormatter.format(metadata!.createdAt!)} ${timeFormatter.format(metadata.createdAt!)}'
            : null;
      }
    } catch (_) {}
    void onEdit(bool value) {
      if (value) {
        _nameController.text = entity is FileSystemFile<NoteFile>
            ? entity.fileNameWithoutExtension
            : entity.fileName;
      }
      setState(() => _editable = value);
      updateKeepAlive();
    }

    void onOpen({bool preview = false}) {
      if (_editable) onEdit(false);
      final callback = preview
          ? widget.onPreview ?? widget.onTap
          : widget.onTap;
      callback();
    }

    void onDelete() => deleteEntities(
      context: context,
      isMobile: widget.isMobile,
      documentSystem: documentSystem,
      entities: {widget.entity.location.path},
      onDelete: (_) => widget.onChanged(null),
    );

    Future<void> onRename(String name) async {
      if (_renaming) return;
      _renaming = true;
      final onChanged = widget.onChanged;
      FileSystemEntity<NoteFile>? renamed;
      try {
        renamed = await moveDocumentAsset(
          fileSystem.settingsCubit,
          entity,
          () => documentSystem.renameAssetWithName(entity, name),
          editor: context.read<DocumentBloc?>(),
        );
      } catch (error, stackTrace) {
        talker.error('Could not rename file or folder', error, stackTrace);
      } finally {
        _renaming = false;
      }
      if (renamed == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).assetRenameFailed),
          ),
        );
        return;
      }
      if (mounted) onEdit(false);
      if (!identical(renamed, entity)) onChanged(renamed);
    }

    final draggable = LongPressDraggable<DocumentDrag>(
      data: DocumentDrag(widget.entity.location, remote),
      feedback: Material(
        elevation: 5,
        child: SizedBox(
          width: 200,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              widget.entity.fileName,
              style: TextTheme.of(context).bodyMedium,
            ),
          ),
        ),
      ),
      child: ContextFileRegion(
        remote: remote,
        entity: entity,
        settingsCubit: fileSystem.settingsCubit,
        editable: _editable,
        onEdit: onEdit,
        onDelete: onDelete,
        onReload: widget.onReload,
        documentSystem: documentSystem,
        onOpen: widget.onPreview != null ? onOpen : null,
        onSelect: widget.selected == null
            ? () => widget.onSelected(true)
            : null,
        builder: (context, button, controller) => widget.gridView
            ? FileEntityGridItem(
                modifiedText: modifiedText,
                createdText: createdText,
                icon: icon,
                onTap: () => onOpen(preview: true),
                onDelete: onDelete,
                onEdit: onEdit,
                onRename: onRename,
                entity: widget.entity,
                nameController: _nameController,
                collapsed: widget.collapsed,
                editable: _editable,
                active: widget.active || controller.isOpen,
                selected: widget.selected,
                onSelectedChanged: widget.onSelected,
                thumbnail: thumbnail,
                actionButton: button,
              )
            : FileEntityListTile(
                reserveDateSpace: widget.loadDetails != null,
                modifiedText: modifiedText,
                createdText: createdText,
                icon: icon,
                onTap: () => onOpen(preview: true),
                onDelete: onDelete,
                onReload: widget.onReload,
                onEdit: onEdit,
                onRename: onRename,
                entity: widget.entity,
                nameController: _nameController,
                collapsed: widget.collapsed,
                editable: _editable,
                active: widget.active || controller.isOpen,
                selected: widget.selected,
                onSelectedChanged: widget.onSelected,
                thumbnail: thumbnail,
                actionButton: button,
              ),
      ),
    );
    if (widget.entity is FileSystemDirectory) {
      return DragTarget<DocumentDrag>(
        builder: (context, candidateData, rejectedData) {
          return draggable;
        },
        onWillAcceptWithDetails: (data) {
          return data.data.canDropInto(remote, widget.entity.path);
        },
        onAcceptWithDetails: (data) async {
          await dropDocumentAsset(
            context,
            documentSystem,
            data.data,
            widget.entity.path,
          );
          if (!mounted) return;
          widget.onReload();
        },
      );
    }
    return draggable;
  }
}

typedef _FileDetails = ({
  FileMetadata? metadata,
  Uint8List? thumbnail,
  bool locked,
});

_FileDetails? _getFileDetails(
  NoteFile? file,
  ExternalStorage? remote,
  bool showThumbnails,
) {
  if (file == null) return null;
  final encrypted = file.isEncrypted();
  final display =
      showThumbnails ||
          encrypted && readConnectionEncryptionPassword(remote) != null
      ? displayConnectionNoteFile(remote, file)
      : null;
  final metadata = display?.getMetadata();
  final thumbnail = metadata == null ? null : display?.getThumbnail();
  return (
    metadata: metadata,
    thumbnail: thumbnail?.isNotEmpty == true ? thumbnail : null,
    locked: encrypted && metadata == null,
  );
}

class ContextFileRegion extends StatelessWidget {
  final ExternalStorage? remote;
  final DocumentFileSystem documentSystem;
  final FileSystemEntity<NoteFile> entity;
  final SettingsCubit settingsCubit;
  final bool editable;
  final ValueChanged<bool> onEdit;
  final VoidCallback onReload, onDelete;
  final VoidCallback? onSelect;
  final VoidCallback? onOpen;
  final ContextRegionChildBuilder builder;

  const ContextFileRegion({
    super.key,
    required this.remote,
    required this.entity,
    required this.settingsCubit,
    required this.editable,
    required this.onEdit,
    required this.onDelete,
    required this.documentSystem,
    required this.onReload,
    required this.builder,
    this.onOpen,
    this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final syncService = context.read<SyncService>();
    return ContextRegion(
      tooltip: AppLocalizations.of(context).actions,
      menuChildren: [
        if (onOpen != null)
          MenuItemButton(
            onPressed: onOpen,
            leadingIcon: const PhosphorIcon(PhosphorIconsLight.eye),
            child: Text(AppLocalizations.of(context).open),
          ),
        if (canRevealInFileExplorer && remote is! RemoteStorage)
          MenuItemButton(
            onPressed: () async {
              final revealed = await revealInFileExplorer(
                documentSystem.fileSystem,
                entity.location.path,
                directory: entity is FileSystemDirectory,
              );
              if (!revealed && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppLocalizations.of(context).error)),
                );
              }
            },
            leadingIcon: const PhosphorIcon(
              PhosphorIconsLight.folderOpen,
              textDirection: .ltr,
            ),
            child: Text(AppLocalizations.of(context).revealInFileExplorer),
          ),
        if (remote is RemoteStorage)
          FileSyncStatusButton(
            remote: remote! as RemoteStorage,
            location: entity.location,
            directory: entity is FileSystemDirectory,
            menu: true,
            syncService: syncService,
            settingsCubit: settingsCubit,
          ),
        BlocBuilder<SettingsCubit, ButterflySettings>(
          builder: (context, state) {
            final starred = state.isStarred(entity.location);
            return MenuItemButton(
              onPressed: () {
                settingsCubit.toggleStarred(entity.location);
              },
              leadingIcon: starred
                  ? const PhosphorIcon(PhosphorIconsFill.star)
                  : const PhosphorIcon(PhosphorIconsLight.star),
              child: Text(
                starred
                    ? AppLocalizations.of(context).unstar
                    : AppLocalizations.of(context).star,
              ),
            );
          },
        ),
        if (onSelect != null)
          MenuItemButton(
            onPressed: onSelect,
            leadingIcon: const PhosphorIcon(
              PhosphorIconsLight.check,
              textDirection: .ltr,
            ),
            child: Text(AppLocalizations.of(context).select),
          ),
        MenuItemButton(
          onPressed: () =>
              FileSystemAssetMoveDialog.show(
                context,
                assets: [entity.location],
                fileSystem: documentSystem,
              ).then((value) {
                if (value != null) onReload();
              }),
          leadingIcon: const PhosphorIcon(PhosphorIconsLight.arrowsDownUp),
          child: Text(AppLocalizations.of(context).move),
        ),
        if (!editable)
          MenuItemButton(
            onPressed: () => onEdit(true),
            leadingIcon: const PhosphorIcon(PhosphorIconsLight.pencil),
            child: Text(AppLocalizations.of(context).rename),
          ),
        if (entity is FileSystemFile<NoteFile>)
          MenuItemButton(
            onPressed: () async {
              try {
                final data = await loadFileSystemNoteData(
                  documentSystem,
                  entity as FileSystemFile<NoteFile>,
                );
                if (!context.mounted) return;
                if (data == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppLocalizations.of(context).error)),
                  );
                  return;
                }
                exportData(context, data);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppLocalizations.of(context).error)),
                );
              }
            },
            leadingIcon: const PhosphorIcon(PhosphorIconsLight.paperPlaneRight),
            child: Text(AppLocalizations.of(context).export),
          ),
        MenuItemButton(
          onPressed: onDelete,
          leadingIcon: const PhosphorIcon(PhosphorIconsLight.trash),
          child: Text(AppLocalizations.of(context).delete),
        ),
      ],
      builder: builder,
    );
  }
}

class DocumentDrag {
  final AssetLocation location;
  final String? _connection;

  DocumentDrag(this.location, ExternalStorage? storage)
    : _connection = documentConnectionKey(storage);

  bool canDropInto(ExternalStorage? storage, String parent) {
    if (location.remote != (storage?.identifier ?? '') ||
        _connection != documentConnectionKey(storage)) {
      return false;
    }
    final path = location.normalize().path;
    final target = universalPathContext.canonicalize(parent);
    return target != path &&
        target != universalPathContext.dirname(path) &&
        !universalPathContext.isWithin(path, target);
  }
}

Future<void> dropDocumentAsset(
  BuildContext context,
  DocumentFileSystem system,
  DocumentDrag drag,
  String parent,
) async {
  final settings = context.read<SettingsCubit>();
  final editor = context.read<DocumentBloc?>();
  try {
    final path = drag.location.path;
    final source = await system.readAsset(path, readData: false);
    if (source == null ||
        source.location.normalize() != drag.location.normalize() ||
        !drag.canDropInto(settings.getRemote(drag.location.remote), parent)) {
      return;
    }
    final destination = system.normalizePath('$parent/${source.fileName}');
    await moveDocumentAsset(
      settings,
      source,
      () => system.moveAsset(path, destination),
      editor: editor,
    );
  } catch (error, stackTrace) {
    talker.error('Could not move file or folder', error, stackTrace);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error.toString())));
  }
}
