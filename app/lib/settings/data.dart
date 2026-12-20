import 'dart:convert';
import 'dart:io';

import 'package:butterfly/dialogs/bug_report.dart';
import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/api/save.dart';
import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/cubits/transform.dart';
import 'package:butterfly/dialogs/template.dart';
import 'package:butterfly/models/viewport.dart';
import 'package:butterfly/visualizer/connection.dart';
import 'package:butterfly/widgets/file_name_pattern_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:lw_sysapi/lw_sysapi.dart';
import 'package:material_leap/material_leap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:butterfly/services/backup.dart';

import '../dialogs/packs/dialog.dart';

Widget buildDataDirectorySetting(
  BuildContext context,
  ButterflySettings state,
) {
  return ListTile(
    title: Text(AppLocalizations.of(context).dataDirectory),
    leading: const PhosphorIcon(PhosphorIconsLight.folder, textDirection: .ltr),
    subtitle: Column(
      crossAxisAlignment: .start,
      children: [
        state.documentPath.isNotEmpty
            ? FutureBuilder<String>(
                future: getButterflyDirectory(),
                builder: (context, snapshot) {
                  if (snapshot.hasData) return Text(snapshot.data!);
                  return const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(),
                  );
                },
              )
            : Text(AppLocalizations.of(context).defaultPath),
        if (Platform.isAndroid || Platform.isIOS)
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              AppLocalizations.of(context).platformExperimentalWarning,
              style: const TextStyle(color: Colors.red),
            ),
          ),
      ],
    ),
    onTap: () => changeDataDirectory(context),
    trailing: state.documentPath.isNotEmpty
        ? IconButton(
            icon: const PhosphorIcon(
              PhosphorIconsLight.clockClockwise,
              textDirection: .ltr,
            ),
            tooltip: AppLocalizations.of(context).defaultPath,
            onPressed: () => changeDataDirectory(context, path: ''),
          )
        : null,
  );
}

Widget buildDefaultFileNameSetting(
  BuildContext context,
  ButterflySettings state,
) {
  return ListTile(
    leading: const PhosphorIcon(
      PhosphorIconsLight.fileText,
      textDirection: .ltr,
    ),
    title: Text(AppLocalizations.of(context).defaultFileName),
    subtitle: Text(state.defaultFileName),
    onTap: () => _changeDefaultFileName(context, state.defaultFileName),
    trailing: state.defaultFileName == kDefaultFileName
        ? null
        : IconButton(
            icon: const PhosphorIcon(
              PhosphorIconsLight.arrowCounterClockwise,
              textDirection: .ltr,
            ),
            tooltip: LeapLocalizations.of(context).reset,
            onPressed: () => context
                .read<SettingsCubit>()
                .changeDefaultFileName(kDefaultFileName),
          ),
  );
}

Future<void> _changeDefaultFileName(
  BuildContext context,
  String initialValue,
) async {
  final result = await showFileNamePatternDialog(
    context,
    initialValue: initialValue,
    label: AppLocalizations.of(context).defaultFileName,
    allowEmpty: false,
  );
  if (result != null && context.mounted) {
    await context.read<SettingsCubit>().changeDefaultFileName(result);
  }
}

Future<void> changeDataDirectory(BuildContext context, {String? path}) async {
  try {
    final settingsCubit = context.read<SettingsCubit>();
    path ??= Platform.isAndroid
        ? await AndroidSafDirectoryFileSystem.pickDirectory()
        : await SystemFileDialogs.getDirectoryPath();
    if (path == null || !context.mounted) return;
    await changePath(context, settingsCubit, path);
  } catch (e, stackTrace) {
    if (context.mounted) {
      await _showDirectoryError(context, e.toString(), stackTrace);
    }
  }
}

Future<void> _showDirectoryError(
  BuildContext context,
  String message, [
  StackTrace? stackTrace,
]) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(AppLocalizations.of(context).error),
    content: Text(message),
    actions: [
      ReportBugButton(message: message, stackTrace: stackTrace),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(MaterialLocalizations.of(context).closeButtonLabel),
      ),
    ],
  ),
);

Future<void> changePath(
  BuildContext context,
  SettingsCubit settingsCubit,
  String newPath,
) async {
  var oldPath = settingsCubit.state.documentPath;
  final defaultPath = await getButterflyDirectory(usePrefs: false);
  if (!context.mounted) return;
  if (oldPath.isEmpty) {
    oldPath = defaultPath;
  }
  var movedPath = newPath;
  if (movedPath.isEmpty) {
    movedPath = defaultPath;
  }

  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(AppLocalizations.of(context).warning),
      scrollable: true,
      content: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          Text(AppLocalizations.of(context).changeDataDirectoryWarningContent),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    oldPath,
                    style: TextStyle(
                      decoration: TextDecoration.lineThrough,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    movedPath,
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(MaterialLocalizations.of(context).continueButtonLabel),
        ),
      ],
    ),
  );

  if (confirm != true || !context.mounted) return;

  final documentSystem = context
      .read<ButterflyFileSystem>()
      .buildDocumentSystem();
  if (oldPath != movedPath &&
      !await documentSystem.moveAbsolute(oldPath, movedPath)) {
    if (!context.mounted) return;
    return _showDirectoryError(
      context,
      AppLocalizations.of(context).dataDirectoryMoveFailed,
    );
  }
  await settingsCubit.changeDocumentPath(newPath);
}

Future<void> openSyncModeModal(BuildContext context) => showLeapBottomSheet(
  context: context,
  titleBuilder: (ctx) => Text(AppLocalizations.of(ctx).syncMode),
  childrenBuilder: (ctx) {
    final settingsCubit = context.read<SettingsCubit>();
    void changeSyncMode(SyncMode syncMode) {
      settingsCubit.changeSyncMode(syncMode);
      Navigator.of(context).pop();
    }

    return [
      ...SyncMode.values.map((syncMode) {
        return ListTile(
          title: Text(syncMode.getLocalizedName(context)),
          leading: PhosphorIcon(syncMode.getIcon()),
          selected: syncMode == settingsCubit.state.syncMode,
          onTap: () => changeSyncMode(syncMode),
        );
      }),
      const SizedBox(height: 32),
    ];
  },
);

/* 
  Future<void> _openIceServersModal(BuildContext context) {
    final settingsCubit = context.read<SettingsCubit>();
    return showLeapBottomSheet(
        context: context,
        title: AppLocalizations.of(context).iceServers,
        actionsBuilder: (ctx) => [
              IconButton.outlined(
                onPressed: () async {
                  Navigator.of(context).pop();
                  await settingsCubit.resetIceServers();
                  _openIceServersModal(context);
                },
                icon: const PhosphorIcon(
                    PhosphorIconsLight.clockCounterClockwise),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: () async {
                  Navigator.of(context).pop();
                  final result = await showDialog<String>(
                    context: context,
                    builder: (_) => NameDialog(
                      title: AppLocalizations.of(context).enterUrl,
                      hint: AppLocalizations.of(context).url,
                    ),
                  );
                  if (result == null) return;
                  await settingsCubit.addIceServer(result);
                  _openIceServersModal(context);
                },
                icon: const PhosphorIcon(PhosphorIconsLight.plus),
              ),
            ],
        childrenBuilder: (ctx) {
          final settings = settingsCubit.state;
          final servers = List.of(settings.iceServers);

          return [
            ...servers.map((server) {
              return Dismissible(
                key: Key(server),
                background: Container(color: Colors.red),
                child: ListTile(
                  title: Text(server),
                ),
                onDismissed: (direction) {
                  settingsCubit.removeIceServer(server);
                  servers.remove(server);
                },
              );
            }),
          ];
        });
  } */

void openTemplatesDialog(BuildContext context) {
  showDialog(context: context, builder: (ctx) => const TemplateDialog());
}

void openPacksDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => MultiBlocProvider(
      providers: [
        BlocProvider(
          lazy: false,
          create: (ctx) {
            final transformCubit = TransformCubit(
              MediaQuery.devicePixelRatioOf(context),
            );
            return DocumentBloc.placeholder(
              context.read<ButterflyFileSystem>(),
              EditorController(
                context.read<SettingsCubit>(),
                transformCubit,
                CameraViewport.unbaked(),
              ),
              context.read<WindowCubit>(),
            );
          },
        ),
      ],
      child: const PacksDialog(globalOnly: true),
    ),
  );
}

Future<void> exportData(BuildContext context) async {
  final localizations = AppLocalizations.of(context);
  bool exportDocuments = true;
  bool exportPacks = true;
  bool exportTemplates = true;
  double? exportProgress;

  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          final isExporting = exportProgress != null;
          return AlertDialog(
            title: Text(localizations.exportAllFiles),
            content: Column(
              mainAxisSize: .min,
              children: [
                CheckboxListTile(
                  title: Text(localizations.files),
                  value: exportDocuments,
                  onChanged: isExporting
                      ? null
                      : (value) =>
                            setState(() => exportDocuments = value ?? false),
                ),
                CheckboxListTile(
                  title: Text(localizations.packs),
                  value: exportPacks,
                  onChanged: isExporting
                      ? null
                      : (value) => setState(() => exportPacks = value ?? false),
                ),
                CheckboxListTile(
                  title: Text(localizations.templates),
                  value: exportTemplates,
                  onChanged: isExporting
                      ? null
                      : (value) =>
                            setState(() => exportTemplates = value ?? false),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: isExporting
                    ? null
                    : () => Navigator.of(context).pop(),
                child: Text(
                  MaterialLocalizations.of(context).cancelButtonLabel,
                ),
              ),
              TextButton(
                onPressed: isExporting
                    ? null
                    : () async {
                        if (!exportDocuments &&
                            !exportPacks &&
                            !exportTemplates) {
                          return;
                        }

                        setState(() => exportProgress = -1.0);

                        try {
                          final fs = context.read<ButterflyFileSystem>();
                          final bytes = await createButterflyDataArchive(
                            fs,
                            documents: exportDocuments,
                            packs: exportPacks,
                            templates: exportTemplates,
                            onProgress: (progress) =>
                                setState(() => exportProgress = progress),
                          );

                          if (context.mounted) {
                            Navigator.of(context).pop();
                            exportZip(context, bytes);
                          }
                        } catch (e) {
                          if (context.mounted) {
                            setState(() => exportProgress = null);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        }
                      },
                child: isExporting
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          value: exportProgress! < 0 ? null : exportProgress,
                        ),
                      )
                    : Text(localizations.export),
              ),
            ],
          );
        },
      );
    },
  );
}

void importSettings(BuildContext context) async {
  final settingsCubit = context.read<SettingsCubit>();
  final result = await SystemFileDialogs.pickFile(extensions: ['json']);
  final bytes = await result?.readAsBytes();
  if (bytes == null) return;
  final data = utf8.decode(bytes);
  try {
    await settingsCubit.importSettings(data);
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(e.toString())));
  }
}

void exportSettings(BuildContext context) async {
  final settingsCubit = context.read<SettingsCubit>();
  await exportFile(
    bytes: utf8.encode(await settingsCubit.exportSettings()),
    context: context,
    fileExtension: 'json',
    fileName: 'settings',
    label: AppLocalizations.of(context).exportSettingsToFile,
    mimeType: 'application/json',
    uniformTypeIdentifier: 'public.json',
  );
}
