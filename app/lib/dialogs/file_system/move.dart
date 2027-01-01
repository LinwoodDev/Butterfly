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
  const FileSystemAssetMoveDialog({
    super.key,
    this.moveMode,
    this.openDocument,
    required this.assets,
    required this.fileSystem,
  });

  @override
  State<FileSystemAssetMoveDialog> createState() =>
      _FileSystemAssetMoveDialogState();
}

class _FileSystemAssetMoveDialogState extends State<FileSystemAssetMoveDialog> {
  final TextEditingController _nameController = .new();
  Future<FileSystemEntity<NoteFile>?>? _singleAsset;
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

  Future<(String, NoteFile?)> _copyAsset(
    DocumentFileSystem sourceFileSystem,
    DocumentFileSystem destinationFileSystem,
    FileSystemEntity<NoteFile> asset,
    String newPath,
  ) async {
    if (asset is FileSystemFile<NoteFile>) {
      var data = asset.data;
      if (data == null) {
        final source = await sourceFileSystem.getAsset(
          asset.path,
          listLevel: noListLevel,
          readData: true,
        );
        if (source is FileSystemFile<NoteFile>) {
          data = source.data;
        }
      }
      if (data == null) throw StateError('Cannot read ${asset.path}');
      // A queued upload can still fail after the local source is deleted.
      final file = await destinationFileSystem.createFile(
        newPath,
        data,
        forceSync: true,
      );
      return (file.path, identical(file.data, data) ? null : file.data);
    } else if (asset is FileSystemDirectory<NoteFile>) {
      newPath = await destinationFileSystem.findAvailableName(newPath);
      final remote = destinationFileSystem.remoteSystem;
      if (remote == null) {
        await destinationFileSystem.createDirectory(newPath);
      } else {
        await remote.createDirectory(newPath, forceSync: true);
      }
      final source = await sourceFileSystem.getAsset(
        asset.path,
        listLevel: noListLevel,
        readData: false,
      );
      if (source is! FileSystemDirectory<NoteFile>) {
        throw StateError('Cannot read ${asset.path}');
      }
      for (final child in source.assets) {
        await _copyAsset(
          sourceFileSystem,
          destinationFileSystem,
          child,
          '$newPath/${child.fileName}',
        );
      }
    }
    return (newPath, null);
  }

  Future<void> _move(bool duplicate) async {
    if (_moving) return;
    setState(() {
      _moving = true;
      _error = null;
    });
    try {
      final bloc = widget.openDocument;
      if (bloc == null) {
        await _transfer(duplicate);
      } else {
        await bloc.editorController.saveCubit.changePath(
          bloc,
          widget.assets.single,
          () => _transfer(duplicate),
          duplicate: duplicate,
          destination: context.read<SettingsCubit>().getRemote(selectedRemote),
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _moving = false);
    }
  }

  Future<(AssetLocation, NoteFile?)?> _transfer(bool duplicate) async {
    final navigator = Navigator.of(context);
    final newLocations = <AssetLocation>[];
    NoteFile? converted;
    final settingsCubit = context.read<SettingsCubit>();
    final remote = selectedRemote;
    final directory = selectedPath;
    final destination = settingsCubit.getRemote(remote);
    if (remote.isNotEmpty && destination == null) {
      throw StateError('Storage connection "$remote" is unavailable');
    }
    final destinationFileSystem = _buildDocumentSystem(remote);
    final name = _singleAsset == null ? null : _nameController.text;
    if (name != null && (name.trim().isEmpty || name == '.' || name == '..')) {
      return null;
    }
    for (final asset in widget.assets) {
      final sameStorage = asset.remote == remote;
      final sourceFileSystem = asset.remote == widget.assets.first.remote
          ? widget.fileSystem
          : _buildDocumentSystem(asset.remote);
      final source =
          await (_singleAsset ?? _readAsset(sourceFileSystem, asset));
      if (!mounted) return null;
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

      if (sameStorage) {
        if (duplicate && isDirectory) {
          newPath = await sourceFileSystem.findAvailableName(newPath);
        }
        final transferred = duplicate
            ? await sourceFileSystem.duplicateAsset(asset.path, newPath)
            : await sourceFileSystem.moveAsset(asset.path, newPath);
        if (transferred == null) continue;
        newPath = transferred.path;
      } else {
        (newPath, converted) = await _copyAsset(
          sourceFileSystem,
          destinationFileSystem,
          source,
          newPath,
        );
        // The account can be removed or replaced while the upload is running.
        // Keep the source if the uploaded copy is no longer reachable here.
        if (documentConnectionKey(settingsCubit.getRemote(remote)) !=
            documentConnectionKey(destination)) {
          throw StateError(
            'Storage connection "$remote" changed during transfer',
          );
        }
        if (!duplicate) await sourceFileSystem.deleteAsset(asset.path);
      }

      final location = AssetLocation(path: newPath, remote: remote);
      if (!duplicate) {
        await settingsCubit.moveAssetReferences(
          asset,
          location,
          directory: isDirectory,
        );
      }
      newLocations.add(location);
    }
    if (mounted) {
      navigator.pop(newLocations.isEmpty ? null : newLocations);
    }
    return newLocations.length == 1 ? (newLocations.single, converted) : null;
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
              builder: (context, snapshot) => snapshot.hasData
                  ? Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: TextField(
                        decoration: InputDecoration(
                          filled: true,
                          hintText: LeapLocalizations.of(context).name,
                        ),
                        autofocus: true,
                        controller: _nameController,
                      ),
                    )
                  : const SizedBox.shrink(),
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
