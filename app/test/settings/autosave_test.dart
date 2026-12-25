import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/settings/home.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_leap/material_leap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('autosave controls reflect platform support', (tester) async {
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
    expect(find.text('Autosave'), findsOneWidget);
    expect(find.text('Autosave delay'), kIsWeb ? findsNothing : findsOneWidget);
    expect(
      find.textContaining('Save local notes manually'),
      kIsWeb ? findsOneWidget : findsNothing,
    );
    if (kIsWeb) {
      final tile = tester.widget<ListTile>(
        find.widgetWithText(ListTile, 'Autosave'),
      );
      expect(tile.onTap, isNull);
    }
  });
}
