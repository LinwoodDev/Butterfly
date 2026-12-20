import 'package:butterfly/api/device_memory.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/settings/home.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_leap/material_leap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'image cache range stays fixed and exact overrides persist until reset',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      addTearDown(cubit.close);
      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            localizationsDelegates: const [
              ...AppLocalizations.localizationsDelegates,
              LeapLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SettingsDetailsPage(id: 'behaviors', inView: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final setting = find.text('Image cache size');
      await tester.ensureVisible(setting);
      expect(
        find.text('Automatic (${DeviceMemory.automaticImageCacheMiB} MiB)'),
        findsOneWidget,
      );
      Future<void> tap(Finder target) async {
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap(setting);
      final field = find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(TextField),
      );
      final surface = find.ancestor(
        of: field,
        matching: find.byWidgetPredicate(
          (widget) => widget is Material && widget.type == MaterialType.card,
        ),
      );
      expect(tester.getSize(surface).width, lessThanOrEqualTo(400));
      tester.view.physicalSize = const Size(360, 800);
      await tester.pumpAndSettle();
      expect(tester.getSize(surface).width, lessThan(360));
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(1000, 1600);
      await tester.pumpAndSettle();
      final slider = find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(Slider),
      );
      final automatic = find.widgetWithText(FilterChip, 'Automatic');
      final extended = find.widgetWithText(FilterChip, 'Extended range');
      Slider getSlider() => tester.widget<Slider>(slider);
      final initialMax = getSlider().max;
      expect(initialMax, greaterThan(1024));
      expect(tester.widget<FilterChip>(automatic).selected, isTrue);

      final track = tester.getRect(slider);
      await tester.tapAt(track.centerRight - const Offset(4, 0));
      await tester.pumpAndSettle();
      expect(getSlider().value, initialMax);
      expect(getSlider().max, initialMax);
      expect(tester.widget<FilterChip>(automatic).selected, isFalse);

      await tap(extended);
      expect(getSlider().value, initialMax);
      expect(getSlider().max, initialMax * 4);
      await tap(slider);
      expect(getSlider().value, greaterThan(initialMax));
      expect(getSlider().value % 32, 0);
      expect(tester.widget<FilterChip>(extended).onSelected, isNull);

      await tester.enterText(field, '0');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
            .onPressed,
        isNull,
      );
      await tester.enterText(field, '5777');
      await tester.pumpAndSettle();
      await tap(find.text('Save'));
      expect(ButterflySettings.fromPrefs(prefs).imageCacheSizeMiB, 5777);
      expect(cubit.state.toJson()['imageCacheSizeMiB'], 5777);

      await tap(setting);
      expect(getSlider().value, 5777);
      expect(tester.widget<FilterChip>(extended).selected, isTrue);
      await tap(automatic);
      expect(getSlider().value, DeviceMemory.automaticImageCacheMiB);
      await tap(extended);
      expect(getSlider().max, initialMax);
      expect(tester.widget<FilterChip>(automatic).selected, isTrue);
      await tap(find.text('Save'));
      expect(prefs.containsKey('image_cache_size_mib'), isFalse);
      expect(ButterflySettings.fromPrefs(prefs).imageCacheSizeMiB, isNull);
    },
  );
}
