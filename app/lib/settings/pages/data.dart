part of '../home.dart';

final _dataSettingsPage = SettingsLeapPage<ButterflySettings>(
  displayName: (context) => AppLocalizations.of(context).data,
  icon: PhosphorIconsLight.database,
  onReset: (context, state) {
    SearchPreferences.instance.update(const SearchOptions());
    _resetSettingsPage(
      context,
      (current, defaults) => current.copyWith(
        syncMode: defaults.syncMode,
        automaticBackup: defaults.automaticBackup,
        backupRemote: defaults.backupRemote,
        backupIntervalMinutes: defaults.backupIntervalMinutes,
        lastBackup: defaults.lastBackup,
        documentPath: defaults.documentPath,
        defaultFileName: defaults.defaultFileName,
      ),
    );
  },
  sections: {
    'storage': SettingsLeapSection(
      settings: [
        SettingsLeapEnumSetting(
          displayName: (context) => AppLocalizations.of(context).syncMode,
          icon: PhosphorIconsLight.cloudArrowDown,
          enabled: (context, state) => !kIsWeb,
          values: SyncMode.values,
          read: (state) => state.syncMode,
          write: (context, value) =>
              context.read<SettingsCubit>().changeSyncMode(value),
          valueLabel: (context, value) => value.getLocalizedName(context),
          valueDescription: (context, value) => switch (value) {
            .always => AppLocalizations.of(context).syncModeAlwaysDescription,
            .noMobile => AppLocalizations.of(
              context,
            ).syncModeNoMobileDescription,
            .manual => AppLocalizations.of(context).syncModeManualDescription,
          },
        ),
        SettingsLeapCustomSetting(
          displayName: (context) => AppLocalizations.of(context).backup,
          enabled: (context, state) => !kIsWeb,
          builder: buildBackupSetting,
        ),
        SettingsLeapCustomSetting(
          displayName: (context) => AppLocalizations.of(context).dataDirectory,
          enabled: (context, state) => !kIsWeb,
          builder: buildDataDirectorySetting,
        ),
        SettingsLeapCustomSetting(
          displayName: (context) =>
              AppLocalizations.of(context).defaultFileName,
          builder: buildDefaultFileNameSetting,
        ),
        SettingsLeapActionSetting(
          displayName: (context) => AppLocalizations.of(context).templates,
          icon: PhosphorIconsLight.file,
          onTap: openTemplatesDialog,
        ),
        SettingsLeapActionSetting(
          displayName: (context) => AppLocalizations.of(context).packs,
          icon: PhosphorIconsLight.package,
          onTap: openPacksDialog,
        ),
        SettingsLeapActionSetting(
          displayName: (context) =>
              AppLocalizations.of(context).handwritingModels,
          icon: PhosphorIconsLight.penNib,
          onTap: showRecognitionModelsDialog,
        ),
        SettingsLeapCustomSetting(
          displayName: (context) =>
              AppLocalizations.of(context).handwritingIndexing,
          builder: (context, state) => ValueListenableBuilder(
            valueListenable: SearchPreferences.instance,
            builder: (context, options, _) =>
                _handwritingIndexSetting.buildTile(context, options),
          ),
        ),
        SettingsLeapActionSetting(
          displayName: (context) =>
              AppLocalizations.of(context).clearHandwritingCache,
          icon: PhosphorIconsLight.eraser,
          onTap: _clearHandwritingCache,
        ),
        SettingsLeapActionSetting(
          displayName: (context) => AppLocalizations.of(context).exportAllFiles,
          icon: PhosphorIconsLight.export,
          onTap: exportData,
        ),
      ],
    ),
    'settings': SettingsLeapSection(
      settings: [
        SettingsLeapActionSetting(
          displayName: (context) =>
              AppLocalizations.of(context).restoreSettingsFromFile,
          icon: PhosphorIconsLight.arrowSquareIn,
          onTap: importSettings,
        ),
        SettingsLeapActionSetting(
          displayName: (context) =>
              AppLocalizations.of(context).exportSettingsToFile,
          icon: PhosphorIconsLight.arrowSquareOut,
          onTap: exportSettings,
        ),
        SettingsLeapActionSetting(
          displayName: (context) =>
              AppLocalizations.of(context).resetAllSettings,
          icon: PhosphorIconsLight.clockCounterClockwise,
          onTap: _resetAllSettings,
        ),
      ],
    ),
  },
);

final _handwritingIndexSetting =
    SettingsLeapEnumSetting<SearchOptions, IndexMode>(
      displayName: (context) =>
          AppLocalizations.of(context).handwritingIndexing,
      icon: PhosphorIconsLight.magnifyingGlass,
      values: IndexMode.values,
      read: (options) => options.mode,
      write: (context, mode) {
        final preferences = SearchPreferences.instance;
        preferences.update(preferences.value.copyWith(mode: mode));
      },
      valueLabel: (context, mode) => switch (mode) {
        .disabled => AppLocalizations.of(context).off,
        .onDemand => AppLocalizations.of(context).onDemand,
        .automatic => AppLocalizations.of(context).automatic,
      },
      valueDescription: (context, mode) => switch (mode) {
        .disabled => AppLocalizations.of(context).handwritingIndexOff,
        .onDemand => AppLocalizations.of(context).handwritingIndexOnDemand,
        .automatic => AppLocalizations.of(context).handwritingIndexAutomatic,
      },
    );

Future<void> _clearHandwritingCache(BuildContext context) async {
  final loc = AppLocalizations.of(context);
  String message;
  try {
    await HandwritingCache.instance.clear();
    message = loc.handwritingCacheCleared;
  } catch (_) {
    message = loc.handwritingCacheClearFailed;
  }
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

Future<void> _resetAllSettings(BuildContext context) async {
  final localizations = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(localizations.resetAllSettings),
      content: Text(localizations.reallyReset),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(LeapLocalizations.of(context).reset),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) {
    await Future.wait([
      context.read<SettingsCubit>().resetAllSettings(),
      SearchPreferences.instance.update(const SearchOptions()),
      keybinder.resetToDefaults(),
    ]);
  }
}
