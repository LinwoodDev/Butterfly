import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/dialogs/password.dart';
import 'package:butterfly/services/sync.dart';
import 'package:butterfly/theme.dart';
import 'package:butterfly/visualizer/connection.dart';
import 'package:butterfly/widgets/connection_icon_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lw_file_system/lw_file_system.dart';
import 'package:material_leap/material_leap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

Future<bool> showDeleteConnectionDialog(
  BuildContext context,
  String name,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) {
        final loc = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(loc.deleteConnection),
          content: Text(loc.deleteConnectionDescription(name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: ColorScheme.of(context).error,
              ),
              child: Text(loc.delete),
            ),
          ],
        );
      },
    ) ??
    false;

class ConnectionSettingsPage extends StatefulWidget {
  final String remote;
  final bool inView;
  const ConnectionSettingsPage({
    super.key,
    required this.remote,
    this.inView = false,
  });

  @override
  State<ConnectionSettingsPage> createState() => _ConnectionSettingsPageState();
}

class _ConnectionSettingsPageState extends State<ConnectionSettingsPage>
    with TickerProviderStateMixin {
  bool? _isRemote;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _isRemote =
        context.read<SettingsCubit>().getRemote(widget.remote) is RemoteStorage;
    _tabController = TabController(
      length: (_isRemote ?? false) ? 2 : 1,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<FloatingActionButton?> _createFab() => [
    null,
    FloatingActionButton.extended(
      onPressed: _showCreateDialog,
      label: Text(AppLocalizations.of(context).createCache),
      icon: const PhosphorIcon(PhosphorIconsLight.plus),
    ),
  ];

  PreferredSizeWidget? _buildTabs() => (_isRemote ?? false)
      ? TabBar(
          controller: _tabController,
          onTap: (_) => setState(() {}),
          tabs: [
            HorizontalTab(
              icon: const PhosphorIcon(
                PhosphorIconsLight.gear,
                textDirection: .ltr,
              ),
              label: Text(AppLocalizations.of(context).general),
            ),
            HorizontalTab(
              icon: const PhosphorIcon(
                PhosphorIconsLight.files,
                textDirection: .ltr,
              ),
              label: Text(AppLocalizations.of(context).caches),
            ),
          ],
          isScrollable: true,
        )
      : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.inView
          ? AppBar(title: Text(widget.remote), bottom: _buildTabs())
          : WindowTitleBar<SettingsCubit, ButterflySettings>(
              title: Text(widget.remote),
              bottom: _buildTabs(),
            ),
      body: _isRemote == null
          ? Center(child: Text(AppLocalizations.of(context).noConnections))
          : TabBarView(
              controller: _tabController,
              children: [
                _GeneralConnectionSettingsView(
                  identifier: widget.remote,
                  isRemote: _isRemote ?? false,
                ),
                if (_isRemote ?? false)
                  _CachesConnectionSettingsView(identifier: widget.remote),
              ],
            ),
      floatingActionButton: _createFab()[_tabController.index],
    );
  }

  Future<void> _showCreateDialog() async {
    final settingsCubit = context.read<SettingsCubit>();
    final pathController = TextEditingController();
    final success =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(AppLocalizations.of(context).createCache),
            content: TextField(
              controller: pathController,
              onSubmitted: (value) => Navigator.of(context).pop(true),
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).path,
              ),
            ),
            actions: [
              TextButton(
                child: Text(
                  MaterialLocalizations.of(context).cancelButtonLabel,
                ),
                onPressed: () => Navigator.of(context).pop(false),
              ),
              ElevatedButton(
                child: Text(LeapLocalizations.of(context).create),
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ) ??
        false;
    if (!success) return;

    settingsCubit.addCache(widget.remote, pathController.text);
  }
}

class _GeneralConnectionSettingsView extends StatelessWidget {
  final String identifier;
  final bool isRemote;

  const _GeneralConnectionSettingsView({
    required this.identifier,
    required this.isRemote,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: LeapBreakpoints.compact),
        child: ListView(
          children: [
            Card(
              margin: settingsCardMargin,
              child: Padding(
                padding: settingsCardPadding,
                child: Column(
                  crossAxisAlignment: .stretch,
                  children: [
                    Text(
                      AppLocalizations.of(context).manage,
                      style: TextTheme.of(context).headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    BlocBuilder<SettingsCubit, ButterflySettings>(
                      builder: (context, state) {
                        final storage = state.getRemote(identifier);
                        if (storage == null) return const SizedBox.shrink();
                        return ConnectionIconField(
                          value: storage.icon,
                          fallbackIcon: storage.typeIcon(),
                          onChanged: (icon) => context
                              .read<SettingsCubit>()
                              .changeConnectionIcon(identifier, icon),
                        );
                      },
                    ),
                    if (isRemote) ...[
                      BlocBuilder<SettingsCubit, ButterflySettings>(
                        builder: (context, state) {
                          final storage =
                              state.getRemote(identifier) as RemoteStorage?;
                          final isRootCached =
                              storage?.pinnedPaths['documents']?.contains(
                                '/',
                              ) ??
                              false;
                          return CheckboxListTile(
                            value: isRootCached,
                            onChanged: (value) {
                              if (storage == null) return;
                              if (isRootCached) {
                                context.read<SyncService>().removeDocumentCache(
                                  identifier,
                                  '/',
                                );
                              } else {
                                context.read<SettingsCubit>().addCache(
                                  identifier,
                                  '/',
                                );
                              }
                            },
                            title: Text(
                              AppLocalizations.of(context).syncRootDirectory,
                            ),
                            secondary: const PhosphorIcon(
                              PhosphorIconsLight.folder,
                            ),
                          );
                        },
                      ),
                      BlocBuilder<SettingsCubit, ButterflySettings>(
                        builder: (context, state) {
                          final storage =
                              state.getRemote(identifier) as RemoteStorage?;
                          if (storage == null) {
                            return const SizedBox.shrink();
                          }
                          final encryptionEnabled =
                              storage.isConnectionEncryptionEnabled;
                          return Column(
                            children: [
                              if (storage is DavRemoteStorage)
                                ListTile(
                                  key: const ValueKey(
                                    'reauthenticate-connection',
                                  ),
                                  title: Text(
                                    AppLocalizations.of(context).reauthenticate,
                                  ),
                                  leading: const PhosphorIcon(
                                    PhosphorIconsLight.signIn,
                                  ),
                                  onTap: () => _reauthenticateConnection(
                                    context,
                                    storage,
                                  ),
                                ),
                              ListTile(
                                key: ValueKey(
                                  encryptionEnabled
                                      ? 'change-document-encryption-password'
                                      : 'add-document-encryption-password',
                                ),
                                title: Text(
                                  encryptionEnabled
                                      ? AppLocalizations.of(context)
                                            .changeDocumentEncryptionPassword
                                      : AppLocalizations.of(context)
                                            .addDocumentEncryptionPassword,
                                ),
                                leading: const PhosphorIcon(
                                  PhosphorIconsLight.lockKey,
                                ),
                                onTap: () => _setDocumentEncryptionPassword(
                                  context,
                                  storage,
                                  enableEncryption: !encryptionEnabled,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      ListTile(
                        title: Text(AppLocalizations.of(context).clearCaches),
                        leading: const PhosphorIcon(
                          PhosphorIconsLight.fileX,
                          textDirection: .ltr,
                        ),
                        onTap: () {
                          context.read<SyncService>().removeDocumentCache(
                            identifier,
                          );
                        },
                      ),
                    ],
                    ListTile(
                      title: Text(AppLocalizations.of(context).delete),
                      leading: const PhosphorIcon(PhosphorIconsLight.trash),
                      onTap: () async {
                        final settingsCubit = context.read<SettingsCubit>();
                        final storage = settingsCubit.getRemote(identifier);
                        if (storage == null) return;
                        final confirmed = await showDeleteConnectionDialog(
                          context,
                          storage.label,
                        );
                        if (!confirmed || !context.mounted) return;
                        await settingsCubit.deleteRemote(identifier);
                        if (context.mounted) GoRouter.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _reauthenticateConnection(
  BuildContext context,
  DavRemoteStorage storage,
) async {
  final localizations = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final password = await showPasswordDialog(
    context,
    title: localizations.reauthenticate,
    passwordLabel: localizations.authenticationPassword,
  );
  if (password == null) return;

  final temporaryPasswordStorage = InMemoryPasswordStorage()
    ..write(storage, password);
  final isConnected = await DavRemoteDirectoryFileSystem.checkConnectivity(
    storage: storage,
    passwordStorage: temporaryPasswordStorage,
  );
  if (!context.mounted) return;
  if (!isConnected) {
    messenger.showSnackBar(
      SnackBar(content: Text(localizations.cannotConnect)),
    );
    return;
  }

  await passwordStorage.write(storage, password);
  if (!context.mounted) return;
  messenger.showSnackBar(SnackBar(content: Text(localizations.saved)));
  await context.read<SyncService>().syncRemote(storage.identifier);
}

Future<void> _setDocumentEncryptionPassword(
  BuildContext context,
  RemoteStorage storage, {
  required bool enableEncryption,
}) async {
  final localizations = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final settingsCubit = context.read<SettingsCubit>();
  final password = await showPasswordDialog(
    context,
    title: enableEncryption
        ? localizations.addDocumentEncryptionPassword
        : localizations.changeDocumentEncryptionPassword,
    passwordLabel: localizations.documentEncryptionPassword,
    confirm: true,
  );
  if (password == null) return;

  await connectionEncryptionPasswordStorage.write(storage, password);
  if (enableEncryption) {
    await settingsCubit.enableConnectionEncryption(storage.identifier);
  }
  if (!context.mounted) return;
  messenger.showSnackBar(SnackBar(content: Text(localizations.saved)));
}

class _CachesConnectionSettingsView extends StatelessWidget {
  final String identifier;

  const _CachesConnectionSettingsView({required this.identifier});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, ButterflySettings>(
      builder: (context, state) {
        final storage = state.getRemote(identifier);
        if (storage == null || storage is! RemoteStorage) {
          return Center(child: Text(AppLocalizations.of(context).noElements));
        }
        final cached = storage.pinnedPaths['documents'] ?? <String>[];
        return Align(
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: LeapBreakpoints.compact,
            ),
            child: cached.isEmpty
                ? Text(AppLocalizations.of(context).noElements)
                : ListView.builder(
                    itemCount: cached.length,
                    itemBuilder: (context, index) {
                      final current = cached[index];
                      return Dismissible(
                        key: Key(current),
                        onDismissed: (_) {
                          context.read<SyncService>().removeDocumentCache(
                            storage.identifier,
                            current,
                          );
                        },
                        child: ListTile(title: Text(current)),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}
