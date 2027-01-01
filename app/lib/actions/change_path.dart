import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/dialogs/file_system/move.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lw_sysapi/lw_sysapi.dart' show SystemFileDialogs;
import 'package:keybinder/keybinder.dart';
import 'package:lw_file_system/lw_file_system.dart';

class ChangePathIntent extends Intent {
  const ChangePathIntent();
}

const changePathShortcut = ShortcutDefinition(
  id: 'change_path',
  intent: ChangePathIntent(),
  defaultActivator: SingleActivator(LogicalKeyboardKey.keyS, alt: true),
);

class ChangePathAction extends Action<ChangePathIntent> {
  final BuildContext context;

  ChangePathAction(this.context);

  @override
  Future<void> invoke(ChangePathIntent intent) async {
    final bloc = context.read<DocumentBloc>();
    final cubit = bloc.editorController;
    final location = cubit.saveCubit.state.location;
    if (location.path == '') return;
    final DocumentFileSystem fileSystem;
    try {
      fileSystem = context.read<ButterflyFileSystem>().buildDocumentSystem(
        cubit.saveCubit.getRemoteStorage(),
      );
    } on StateError {
      cubit.onSaveFailed?.call();
      return;
    }
    if (location.absolute) {
      final directory = await SystemFileDialogs.getDirectoryPath();
      if (directory == null) return;
      final newPath = universalPathContext.join(
        directory.replaceAll('\\', '/'),
        location.fileName,
      );
      await cubit.saveCubit.changePath(bloc, location, () async {
        if (!await fileSystem.moveAbsolute(location.path, newPath)) return null;
        final moved = location.copyWith(path: newPath);
        await cubit.settingsCubit.moveAssetReferences(location, moved);
        return (moved, null);
      });
      return;
    }
    var asset = await fileSystem.getAsset(location.path);
    if (asset == null) return;
    if (context.mounted) {
      await showDialog<List<AssetLocation>>(
        context: context,
        builder: (context) => FileSystemAssetMoveDialog(
          assets: [location],
          fileSystem: fileSystem,
          openDocument: bloc,
        ),
      );
    }
  }
}
