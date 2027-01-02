import 'package:butterfly/api/document_move.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/l10n/leap_localizations.dart';

import 'tree.dart';

enum MoveMode { duplicate, move }

class FileSystemAssetMoveDialog extends StatefulWidget {
  final MoveMode? moveMode;
  final List<AssetLocation> assets;
  final DocumentFileSystem fileSystem;
  final DocumentBloc? openDocument;
  final bool changePath;
  const FileSystemAssetMoveDialog({
    super.key,
    this.moveMode,
    this.openDocument,
    this.changePath = false,
    required this.assets,
    required this.fileSystem,
  });

  static Future<List<AssetLocation>?> show(
    BuildContext context, {
    required List<AssetLocation> assets,
    required DocumentFileSystem fileSystem,
    bool changePath = false,
  }) {
    final editor = context.read<DocumentBloc?>();
    return showDialog<List<AssetLocation>>(
      context: context,
      builder: (_) => FileSystemAssetMoveDialog(
        openDocument: editor,
        changePath: changePath,
        assets: assets,
        fileSystem: fileSystem,
      ),
    );
  }

  @override
  State<FileSystemAssetMoveDialog> createState() =>
      _FileSystemAssetMoveDialogState();
}

class _FileSystemAssetMoveDialogState extends State<FileSystemAssetMoveDialog> {
  final TextEditingController _nameController = .new();
  Future<FileSystemEntity<NoteFile>?>? _singleAsset;
  late final ButterflySettings _initialSettings;
  late String selectedPath;
  late String selectedRemote;
  bool _moving = false;
  String? _error;

  String get _sourceParent => universalPathContext.dirname(
    widget.fileSystem.normalizePath(widget.assets.first.path),
  );

  @override
  void initState() {
    super.initState();
    _initialSettings = context.read<SettingsCubit>().state;
    selectedPath = _sourceParent;
    selectedRemote = widget.assets.first.remote;
    if (widget.assets.length == 1) {
      _singleAsset = _readAsset(widget.fileSystem, widget.assets.single).then((
        asset,
      ) {
        if (mounted && asset != null) {
          _nameController.text = asset is FileSystemFile<NoteFile>
              ? asset.fileNameWithoutExtension
              : asset.fileName;
        }
        return asset;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  DocumentFileSystem _buildDocumentSystem(String remote) {
    final fileSystem = context.read<ButterflyFileSystem>();
    final storage = context.read<SettingsCubit>().getRemote(remote);
    return fileSystem.buildDocumentSystem(storage);
  }

  Future<FileSystemEntity<NoteFile>?> _readAsset(
    DocumentFileSystem fileSystem,
    AssetLocation location,
  ) => fileSystem.getAsset(
    location.path,
    listLevel: noListLevel,
    readData: false,
  );

  Future<void> _checkPendingChanges(
    DocumentFileSystem system,
    String path,
  ) async {
    final remote = system.remoteSystem;
    if (remote == null) return;
    final operations = await remote.operationsStream.first;
    final normalized = system.normalizePath(path);
    if (operations.any((op) => op.touches(normalized))) {
      throw StateError(
        'Sync pending changes to "$path" before transferring it',
      );
    }
  }

  // Two connections can point at overlapping directories. Deleting the
  // original after copying into one of its descendants would delete both.
  Future<void> _checkDirectoryTarget(
    ExternalStorage? source,
    DocumentFileSystem sourceSystem,
    String sourcePath,
    ExternalStorage? destination,
    DocumentFileSystem destinationSystem,
    String targetPath,
  ) async {
    final parent = universalPathContext.dirname(
      destinationSystem.normalizePath(targetPath),
    );
    final String from, into;
    if (source is RemoteStorage && destination is RemoteStorage) {
      if (source.username != destination.username) return;
      final a = source.buildVariantUri(
        variant: 'documents',
        path: sourceSystem.normalizePath(sourcePath).split('/'),
      )!;
      final b = destination.buildVariantUri(
        variant: 'documents',
        path: parent.split('/'),
      )!;
      if (a.replace(path: '') != b.replace(path: '')) return;
      from = a.path;
      into = b.path;
    } else if (source is! RemoteStorage && destination is! RemoteStorage) {
      from = await sourceSystem.fileSystem.getAbsolutePath(sourcePath);
      into = await destinationSystem.fileSystem.getAbsolutePath(parent);
    } else {
      return;
    }
    if (universalPathContext.equals(from, into) ||
        universalPathContext.isWithin(from, into)) {
      throw StateError('Cannot copy a directory into itself');
    }
  }

  Future<(String, NoteFile?)> _copyAsset(
    DocumentFileSystem sourceFileSystem,
    DocumentFileSystem destinationFileSystem,
    FileSystemEntity<NoteFile> asset,
    String newPath,
    String? openPath,
  ) async {
    // A cached directory may only contain a subset of the server's files.
    // Read every level and each file from the source before deleting anything.
    final source = await sourceFileSystem.readAsset(
      asset.path,
      readData: asset is FileSystemFile<NoteFile>,
      forceRemote: true,
    );
    if (source is FileSystemFile<NoteFile> &&
        asset is FileSystemFile<NoteFile>) {
      final data = source.data;
      if (data == null) throw StateError('Cannot read ${asset.path}');
      // A queued upload can still fail after the local source is deleted.
      final file = await destinationFileSystem.createFile(
        newPath,
        data,
        forceSync: true,
      );
      return (
        file.path,
        sourceFileSystem.normalizePath(asset.path) == openPath &&
                !identical(file.data, data)
            ? file.data
            : null,
      );
    }
    if (source is! FileSystemDirectory<NoteFile> ||
        asset is! FileSystemDirectory<NoteFile>) {
      throw StateError('Cannot read ${asset.path}');
    }
    newPath = await destinationFileSystem.findAvailableName(newPath);
    final remote = destinationFileSystem.remoteSystem;
    if (remote == null) {
      await destinationFileSystem.createDirectory(newPath);
    } else {
      await remote.createDirectory(newPath, forceSync: true);
    }
    NoteFile? converted;
    for (final child in source.assets) {
      final result = await _copyAsset(
        sourceFileSystem,
        destinationFileSystem,
        child,
        '$newPath/${child.fileName}',
        openPath,
      );
      converted ??= result.$2;
    }
    return (newPath, converted);
  }

  Future<void> _move(bool duplicate) async {
    if (_moving) return;
    setState(() {
      _moving = true;
      _error = null;
    });
    try {
      await _transfer(duplicate);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _moving = false);
    }
  }

  Future<void> _transfer(bool duplicate) async {
    final navigator = Navigator.of(context);
    final newLocations = <AssetLocation>[];
    final settingsCubit = context.read<SettingsCubit>();
    final remote = selectedRemote;
    final directory = selectedPath;
    ExternalStorage? checkConnection(String id) {
      if (id.isEmpty) return null;
      final storage = settingsCubit.getRemote(id);
      if (storage == null) {
        throw StateError('Storage connection "$id" is unavailable');
      }
      if (documentConnectionKey(storage) !=
          documentConnectionKey(_initialSettings.getRemote(id))) {
        throw StateError('Storage connection "$id" changed during transfer');
      }
      return storage;
    }

    final destination = checkConnection(remote);
    final destinationFileSystem = _buildDocumentSystem(remote);
    final name = _singleAsset == null ? null : _nameController.text;
    if (name != null && (name.trim().isEmpty || name == '.' || name == '..')) {
      return;
    }
    for (final asset in widget.assets) {
      checkConnection(asset.remote);
      final sameStorage = asset.remote == remote;
      final sourceFileSystem = asset.remote == widget.assets.first.remote
          ? widget.fileSystem
          : _buildDocumentSystem(asset.remote);
      final source =
          await (_singleAsset ?? _readAsset(sourceFileSystem, asset));
      if (!mounted) return;
      if (source == null) continue;

      final isDirectory = source is FileSystemDirectory<NoteFile>;
      final extension = isDirectory ? '' : source.location.fileExtensionWithDot;
      final fileName = name == null ? source.fileName : '$name$extension';
      var newPath = directory == '/' ? '/$fileName' : '$directory/$fileName';
      if (sameStorage &&
          isDirectory &&
          universalPathContext.isWithin(
            sourceFileSystem.normalizePath(source.path),
            sourceFileSystem.normalizePath(newPath),
          )) {
        continue;
      }

      final editor = widget.openDocument;
      if (widget.changePath &&
          editor?.editorController.saveCubit.state.location != asset) {
        throw StateError('The open document has changed');
      }
      final location = await transferDocumentAsset(
        settings: settingsCubit,
        editor: duplicate && !widget.changePath ? null : editor,
        source: asset,
        directory: isDirectory,
        destination: destination,
        duplicate: duplicate,
        transfer: (openPath) async {
          final origin = checkConnection(asset.remote);
          checkConnection(remote);
          NoteFile? converted;
          if (sameStorage) {
            if (duplicate && isDirectory) {
              newPath = await sourceFileSystem.findAvailableName(newPath);
            }
            final transferred = duplicate
                ? await sourceFileSystem.duplicateAsset(asset.path, newPath)
                : await sourceFileSystem.moveAsset(asset.path, newPath);
            if (transferred == null) return null;
            newPath = transferred.path;
          } else {
            if (isDirectory) {
              await _checkDirectoryTarget(
                origin,
                sourceFileSystem,
                asset.path,
                destination,
                destinationFileSystem,
                newPath,
              );
            }
            await _checkPendingChanges(sourceFileSystem, asset.path);
            (newPath, converted) = await _copyAsset(
              sourceFileSystem,
              destinationFileSystem,
              source,
              newPath,
              openPath,
            );
            // A connection or the upload queue can change during the copy.
            await _checkPendingChanges(sourceFileSystem, asset.path);
            checkConnection(asset.remote);
            checkConnection(remote);
            if (!duplicate) {
              await sourceFileSystem.deleteAsset(asset.path);
            }
          }

          return (AssetLocation(path: newPath, remote: remote), converted);
        },
      );
      if (location != null) newLocations.add(location);
    }
    if (mounted) {
      navigator.pop(newLocations.isEmpty ? null : newLocations);
    }
  }

  @override
  Widget build(BuildContext context) {
    String title = switch (widget.moveMode) {
      .duplicate => AppLocalizations.of(context).duplicate,
      .move => AppLocalizations.of(context).move,
      _ => AppLocalizations.of(context).changeDocumentPath,
    };
    final settings = context.watch<SettingsCubit>().state;
    final destinationFileSystem = _buildDocumentSystem(selectedRemote);
    final dialog = AlertDialog(
      actions: [
        TextButton(
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          onPressed: () => Navigator.of(context).pop(null),
        ),
        if (widget.moveMode != null)
          ElevatedButton(
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
            onPressed: () => _move(widget.moveMode == .duplicate),
          ),
        if (widget.moveMode == null) ...[
          ElevatedButton(
            onPressed: () => _move(true),
            child: Text(AppLocalizations.of(context).duplicate),
          ),
          ElevatedButton(
            onPressed: () => _move(false),
            child: Text(AppLocalizations.of(context).move),
          ),
        ],
      ],
      title: Text(title),
      scrollable: true,
      content: Column(
        mainAxisSize: .min,
        children: [
          if (_moving) const LinearProgressIndicator(),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (settings.connections.isNotEmpty)
            DropdownMenu<String>(
              label: Text(AppLocalizations.of(context).source),
              width: 300,
              dropdownMenuEntries: [
                DropdownMenuEntry(
                  value: '',
                  label: AppLocalizations.of(context).local,
                ),
                ...settings.connections.map(
                  (e) => DropdownMenuEntry(value: e.identifier, label: e.label),
                ),
              ],
              initialSelection: selectedRemote,
              onSelected: (value) {
                final remote = value ?? '';
                if (remote == selectedRemote) return;
                setState(() {
                  selectedRemote = remote;
                  selectedPath = remote == widget.assets.first.remote
                      ? _sourceParent
                      : '/';
                });
              },
            ),
          const SizedBox(height: 16),
          FileSystemDirectoryTreeView(
            key: ValueKey(selectedRemote),
            fileSystem: destinationFileSystem,
            path: '/',
            selectedPath: selectedPath,
            onPathSelected: (path) => setState(() => selectedPath = path),
            initialExpanded: true,
          ),
          if (_singleAsset != null)
            FutureBuilder(
              future: _singleAsset,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(
                    snapshot.error.toString(),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
                if (!snapshot.hasData) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: TextField(
                    decoration: InputDecoration(
                      filled: true,
                      hintText: LeapLocalizations.of(context).name,
                    ),
                    autofocus: true,
                    controller: _nameController,
                  ),
                );
              },
            ),
        ],
      ),
    );
    return PopScope(
      canPop: !_moving,
      child: AbsorbPointer(absorbing: _moving, child: dialog),
    );
  }
}
