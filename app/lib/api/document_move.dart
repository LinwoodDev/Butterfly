import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:lw_file_system/lw_file_system.dart';

/// Serialize a move of the open note (or its parent) with pending saves.
/// The transfer returns the actual destination after resolving name conflicts
/// and any converted bytes for the open note.
Future<AssetLocation?> transferDocumentAsset({
  required SettingsCubit settings,
  required DocumentBloc? editor,
  required AssetLocation source,
  required bool directory,
  required ExternalStorage? destination,
  required Future<(AssetLocation, NoteFile?)?> Function(String? openPath)
  transfer,
  bool duplicate = false,
}) async {
  final current = editor?.editorController.saveCubit.state.location;
  final from = source.normalize().path;
  final path =
      current == null ||
          current.isEmpty ||
          current.absolute ||
          current.remote != source.remote
      ? null
      : current.normalize().path;
  AssetLocation? target;
  if (editor != null &&
      current != null &&
      path != null &&
      (path == from ||
          (directory && universalPathContext.isWithin(from, path)))) {
    await editor.editorController.saveCubit.changePath(
      editor,
      current,
      () async {
        final result = await transfer(path);
        if (result == null) return null;
        final (location, converted) = result;
        target = location;
        final moved = directory
            ? location.copyWith(
                path: universalPathContext.join(
                  location.path,
                  universalPathContext.relative(path, from: from),
                ),
              )
            : location;
        return (moved, converted);
      },
      destination: destination,
      duplicate: duplicate,
    );
  } else {
    target = (await transfer(null))?.$1;
  }
  final moved = target;
  if (!duplicate && moved != null && moved != source) {
    await settings.moveAssetReferences(source, moved, directory: directory);
  }
  return moved;
}

Future<FileSystemEntity<NoteFile>?> moveDocumentAsset(
  SettingsCubit settings,
  FileSystemEntity<NoteFile> asset,
  Future<FileSystemEntity<NoteFile>?> Function() move, {
  DocumentBloc? editor,
}) async {
  final storage = settings.getRemote(asset.remote);
  if (asset.location.isRemote && storage == null) {
    throw StateError('Storage connection "${asset.remote}" is unavailable');
  }
  FileSystemEntity<NoteFile>? result;
  await transferDocumentAsset(
    settings: settings,
    editor: editor,
    source: asset.location,
    directory: asset is FileSystemDirectory<NoteFile>,
    destination: storage,
    transfer: (_) async {
      final moved = await move();
      result = moved;
      if (moved == null || identical(moved, asset)) return null;
      return (asset.location.copyWith(path: moved.path), null);
    },
  );
  return result;
}
