part of '../../home.dart';

final _behaviorsSettingsPage = SettingsLeapPage<ButterflySettings>(
  displayName: (context) => AppLocalizations.of(context).behaviors,
  icon: PhosphorIconsLight.faders,
  onReset: (context, state) => _resetSettingsPage(
    context,
    (current, defaults) => current.copyWith(
      autosave: defaults.autosave,
      showSaveButton: defaults.showSaveButton,
      delayedAutosave: defaults.delayedAutosave,
      autosaveDelaySeconds: defaults.autosaveDelaySeconds,
      onStartup: defaults.onStartup,
      startInFullScreen: defaults.startInFullScreen,
      limitViewportMultiplier: defaults.limitViewportMultiplier,
      limitViewportPositive: defaults.limitViewportPositive,
      renderResolution: defaults.renderResolution,
      imageCacheSizeMiB: defaults.imageCacheSizeMiB,
      bringMovedElementsToFront: defaults.bringMovedElementsToFront,
      spreadPages: defaults.spreadPages,
      imageScale: defaults.imageScale,
      rotationStep: defaults.rotationStep,
      zoomStep: defaults.zoomStep,
      collaboration: defaults.collaboration,
    ),
  ),
  children: {'persistence': _persistenceSettingsPage},
  sections: {
    'behavior': SettingsLeapSection(
      settings: [
        if (kIsWeb)
          SettingsLeapCustomSetting(
            id: 'autosave',
            displayName: (context) => AppLocalizations.of(context).autosave,
            keywordsBuilder: (context) => [AppLocalizations.of(context).save],
            builder: (context, state) => ListTile(
              leading: const PhosphorIcon(PhosphorIconsLight.floppyDisk),
              title: Text(AppLocalizations.of(context).autosave),
              subtitle: Text(
                AppLocalizations.of(context).webManualSaveDescription,
              ),
            ),
          )
        else
          SettingsLeapListSetting<ButterflySettings, _AutosaveMode>(
            id: 'autosave',
            displayName: (context) => AppLocalizations.of(context).autosave,
            icon: PhosphorIconsLight.floppyDisk,
            keywordsBuilder: (context) => [AppLocalizations.of(context).save],
            options: [
              SettingsLeapOption(
                id: 'enabled',
                value: _AutosaveMode.enabled,
                displayName: (context) => AppLocalizations.of(context).yes,
                descriptionBuilder: (context) =>
                    AppLocalizations.of(context).autosaveEnabledDescription,
              ),
              SettingsLeapOption(
                id: 'delayed',
                value: _AutosaveMode.delayed,
                displayName: (context) => AppLocalizations.of(context).delay,
                descriptionBuilder: (context) =>
                    AppLocalizations.of(context).autosaveDelayedDescription,
              ),
              SettingsLeapOption(
                id: 'showSaveButton',
                value: _AutosaveMode.showSaveButton,
                displayName: (context) =>
                    AppLocalizations.of(context).yesButShowButtons,
                descriptionBuilder: (context) =>
                    AppLocalizations.of(context).autosaveShowButtonDescription,
              ),
              SettingsLeapOption(
                id: 'disabled',
                value: _AutosaveMode.disabled,
                displayName: (context) => AppLocalizations.of(context).no,
                descriptionBuilder: (context) =>
                    AppLocalizations.of(context).autosaveDisabledDescription,
              ),
            ],
            read: _readAutosaveMode,
            write: (context, value) => switch (value) {
              _AutosaveMode.enabled =>
                context.read<SettingsCubit>().changeAutosave(true),
              _AutosaveMode.delayed =>
                context.read<SettingsCubit>().changeAutosave(
                  null,
                  delayed: true,
                ),
              _AutosaveMode.showSaveButton =>
                context.read<SettingsCubit>().changeAutosave(null),
              _AutosaveMode.disabled =>
                context.read<SettingsCubit>().changeAutosave(false),
            },
          ),
        SettingsLeapCustomSetting(
          displayName: (context) => AppLocalizations.of(context).autosaveDelay,
          enabled: (context, state) =>
              !kIsWeb && state.autosave && state.delayedAutosave,
          builder: _autosaveDelaySetting,
        ),
        SettingsLeapEnumSetting(
          displayName: (context) => AppLocalizations.of(context).onStartup,
          icon: PhosphorIconsLight.arrowFatLineUp,
          values: StartupBehavior.values,
          read: (state) => state.onStartup,
          write: (context, value) =>
              context.read<SettingsCubit>().changeStartupBehavior(value),
          valueLabel: _startupBehaviorName,
          valueDescription: (context, value) => switch (value) {
            .openHomeScreen => AppLocalizations.of(
              context,
            ).onStartupHomeScreenDescription,
            .openLastNote => AppLocalizations.of(
              context,
            ).onStartupLastNoteDescription,
            .openNewNote => AppLocalizations.of(
              context,
            ).onStartupNewNoteDescription,
          },
        ),
        SettingsLeapActionSetting(
          displayName: (context) =>
              AppLocalizations.of(context).persistenceDocumentStates,
          hintBuilder: (context) =>
              AppLocalizations.of(context).persistenceDocumentStatesDescription,
          icon: PhosphorIconsLight.database,
          onTap: _openPersistenceSettings,
        ),
        SettingsLeapActionSetting(
          displayName: (context) =>
              AppLocalizations.of(context).collaborationOptions,
          hintBuilder: (context) =>
              AppLocalizations.of(context).collaborationOptionsDescription,
          icon: PhosphorIconsLight.chatTeardrop,
          onTap: (context) => showCollaborationOptionsDialog(context),
        ),
        SettingsLeapBoolSetting(
          displayName: (context) =>
              AppLocalizations.of(context).startInFullScreen,
          hintBuilder: (context) =>
              AppLocalizations.of(context).startInFullScreenDescription,
          icon: PhosphorIconsLight.arrowsOut,
          read: (state) => state.startInFullScreen,
          write: (context, value) =>
              context.read<SettingsCubit>().changeStartInFullScreen(value),
        ),
        SettingsLeapListSetting<ButterflySettings, double?>(
          id: 'contentViewport',
          displayName: (context) =>
              AppLocalizations.of(context).contentViewport,
          hintBuilder: (context) =>
              AppLocalizations.of(context).contentViewportDescription,
          icon: PhosphorIconsLight.appWindow,
          options: [
            SettingsLeapOption(
              id: 'off',
              value: null,
              displayName: (context) => AppLocalizations.of(context).off,
            ),
            SettingsLeapOption(
              id: '1x',
              value: 1,
              displayName: (context) => '1x',
            ),
            SettingsLeapOption(
              id: '1.5x',
              value: 1.5,
              displayName: (context) => '1.5x',
            ),
            SettingsLeapOption(
              id: '2x',
              value: 2,
              displayName: (context) => '2x',
            ),
            SettingsLeapOption(
              id: '3x',
              value: 3,
              displayName: (context) => '3x',
            ),
          ],
          read: (state) => state.limitViewportMultiplier,
          write: (context, value) => context
              .read<SettingsCubit>()
              .changeLimitViewportMultiplier(value),
        ),
        SettingsLeapBoolSetting(
          displayName: (context) =>
              AppLocalizations.of(context).limitViewportToPositiveCoordinates,
          hintBuilder: (context) =>
              AppLocalizations.of(context).limitViewportPositiveDescription,
          icon: PhosphorIconsLight.plusSquare,
          read: (state) => state.limitViewportPositive,
          write: (context, value) =>
              context.read<SettingsCubit>().changeLimitViewportPositive(value),
        ),
        SettingsLeapEnumSetting(
          displayName: (context) =>
              AppLocalizations.of(context).renderResolution,
          icon: PhosphorIconsLight.sparkle,
          values: RenderResolution.values,
          read: (state) => state.renderResolution,
          write: (context, value) =>
              context.read<SettingsCubit>().changeRenderResolution(value),
          valueLabel: _renderResolutionName,
          valueDescription: (context, value) => switch (value) {
            .performance => AppLocalizations.of(context).performanceDescription,
            .normal => AppLocalizations.of(context).normalDescription,
            .high => AppLocalizations.of(context).highDescription,
          },
        ),
        SettingsLeapCustomSetting(
          id: 'imageCacheSize',
          displayName: (context) => AppLocalizations.of(context).imageCacheSize,
          builder: _imageCacheSizeSetting,
        ),
        SettingsLeapBoolSetting(
          displayName: (context) =>
              AppLocalizations.of(context).bringMovedElementsToFront,
          hintBuilder: (context) =>
              AppLocalizations.of(context).bringMovedElementsToFrontDescription,
          icon: PhosphorIconsLight.stack,
          read: (state) => state.bringMovedElementsToFront,
          write: (context, value) => context
              .read<SettingsCubit>()
              .changeBringMovedElementsToFront(value),
        ),
        SettingsLeapCustomSetting(
          displayName: (context) => AppLocalizations.of(context).rotationStep,
          builder: _rotationStepSetting,
        ),
        SettingsLeapCustomSetting(
          displayName: (context) => AppLocalizations.of(context).zoomStep,
          descriptionBuilder: (context) =>
              AppLocalizations.of(context).zoomStepDescription,
          builder: _zoomStepSetting,
        ),
      ],
    ),
    'import': SettingsLeapSection(
      displayName: (context) => AppLocalizations.of(context).import,
      settings: [
        SettingsLeapBoolSetting(
          displayName: (context) => AppLocalizations.of(context).spreadToPages,
          hintBuilder: (context) =>
              AppLocalizations.of(context).spreadPagesDescription,
          icon: PhosphorIconsLight.arrowsOutSimple,
          read: (state) => state.spreadPages,
          write: (context, value) =>
              context.read<SettingsCubit>().changeSpreadPages(value),
        ),
        SettingsLeapCustomSetting(
          displayName: (context) => AppLocalizations.of(context).imageScale,
          builder: _imageScaleSetting,
        ),
      ],
    ),
  },
);

enum _AutosaveMode { enabled, delayed, showSaveButton, disabled }

_AutosaveMode _readAutosaveMode(ButterflySettings state) {
  if (!state.autosave) return _AutosaveMode.disabled;
  if (state.delayedAutosave) return _AutosaveMode.delayed;
  if (state.showSaveButton) return _AutosaveMode.showSaveButton;
  return _AutosaveMode.enabled;
}

String _renderResolutionName(BuildContext context, RenderResolution value) =>
    switch (value) {
      .performance => AppLocalizations.of(context).performance,
      .normal => AppLocalizations.of(context).normal,
      .high => AppLocalizations.of(context).high,
    };

Widget _imageCacheSizeSetting(BuildContext context, ButterflySettings state) {
  final strings = AppLocalizations.of(context);
  final size = DeviceMemory.imageCacheMiB(state.imageCacheSizeMiB);
  return ListTile(
    leading: const PhosphorIcon(PhosphorIconsLight.image),
    title: Text(strings.imageCacheSize),
    subtitle: Text(
      DeviceMemory.isValidImageCacheMiB(state.imageCacheSizeMiB)
          ? '$size MiB'
          : '${strings.automatic} ($size MiB)',
    ),
    onTap: () async {
      final recommended = DeviceMemory.automaticImageCacheMiB.toDouble();
      var automatic = !DeviceMemory.isValidImageCacheMiB(
        state.imageCacheSizeMiB,
      );
      var value = size.toDouble();
      const step = 32.0;
      final standardMax = math.max(2048.0, recommended * 8);
      final extendedMax = math.max(
        standardMax * 4,
        (size / step).ceil() * step,
      );
      var extended = size > standardMax;
      final result = await showDialog<int>(
        context: context,
        builder: (context) => Dialog(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: StatefulBuilder(
              builder: (context, setState) {
                final valid =
                    value.isFinite &&
                    DeviceMemory.isValidImageCacheMiB(value.round());
                final maximum = extended ? extendedMax : standardMax;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      strings.imageCacheSize,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    Text(strings.imageCacheSizeDescription),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        FilterChip(
                          label: Text(strings.automatic),
                          selected: automatic,
                          onSelected: (selected) => setState(() {
                            automatic = selected;
                            if (selected) value = recommended;
                          }),
                        ),
                        FilterChip(
                          label: Text(strings.extendedSliderRange),
                          selected: extended,
                          onSelected: extended && value > standardMax
                              ? null
                              : (selected) =>
                                    setState(() => extended = selected),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ExactSlider(
                      header: Text('32–${maximum.toInt()} MiB'),
                      label: 'MiB',
                      inline: false,
                      min: 32,
                      max: maximum,
                      sliderStep: step,
                      fractionDigits: 0,
                      value: value,
                      onChanged: (next) => setState(() {
                        if (next != value) automatic = false;
                        value = next;
                      }),
                      subtitle: valid
                          ? null
                          : Text(
                              strings.shouldANumber,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                    ),
                    const SizedBox(height: 16),
                    OverflowBar(
                      alignment: MainAxisAlignment.end,
                      overflowAlignment: OverflowBarAlignment.end,
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            MaterialLocalizations.of(context).cancelButtonLabel,
                          ),
                        ),
                        FilledButton(
                          onPressed: valid
                              ? () => Navigator.pop(
                                  context,
                                  automatic ? 0 : value.round(),
                                )
                              : null,
                          child: Text(strings.save),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
      if (!context.mounted || result == null) return;
      await context.read<SettingsCubit>().changeImageCacheSizeMiB(
        result == 0 ? null : result,
      );
    },
  );
}

Widget _autosaveDelaySetting(BuildContext context, ButterflySettings state) {
  return ExactSlider(
    leading: const PhosphorIcon(PhosphorIconsLight.clock),
    header: Text(AppLocalizations.of(context).autosaveDelay),
    value: state.autosaveDelaySeconds.toDouble(),
    min: 1,
    max: 10,
    sliderStep: 1,
    defaultValue: 3,
    fractionDigits: 0,
    onChangeEnd: (value) =>
        context.read<SettingsCubit>().changeAutosaveDelaySeconds(value.toInt()),
  );
}

Widget _rotationStepSetting(BuildContext context, ButterflySettings state) {
  return ExactSlider(
    leading: const PhosphorIcon(
      PhosphorIconsLight.arrowClockwise,
      textDirection: .ltr,
    ),
    min: 1,
    max: 90,
    sliderStep: 1,
    defaultValue: kDefaultRotationStep,
    fractionDigits: 0,
    value: state.rotationStep,
    label: '°',
    header: Text(AppLocalizations.of(context).rotationStep),
    onChangeEnd: (value) =>
        context.read<SettingsCubit>().changeRotationStep(value),
  );
}

Widget _zoomStepSetting(BuildContext context, ButterflySettings state) {
  return ExactSlider(
    leading: const PhosphorIcon(PhosphorIconsLight.magnifyingGlass),
    min: 1,
    max: 100,
    sliderStep: 1,
    defaultValue: kDefaultZoomStep * 100,
    fractionDigits: 0,
    value: state.zoomStep * 100,
    label: '%',
    header: Text(AppLocalizations.of(context).zoomStep),
    bottom: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(AppLocalizations.of(context).zoomStepDescription),
    ),
    onChangeEnd: (value) =>
        context.read<SettingsCubit>().changeZoomStep(value / 100),
  );
}
