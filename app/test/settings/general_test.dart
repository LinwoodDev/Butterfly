import 'package:butterfly/api/system_information.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/settings/home.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_leap/material_leap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('only selected system details reach the GitHub form', () {
    final device = LinuxDeviceInfo(
      name: 'Fedora Linux',
      id: 'fedora',
      prettyName: 'Fedora Linux 43 (Workstation Edition)',
      machineId: 'private-id',
    );
    final info = SystemInformation('2.6.0+212', device, 8192);
    final uri = info.bugReportUri(includeSystemInfo: true);
    expect(uri.queryParameters['version'], '2.6.0+212');
    expect(uri.queryParameters['platform'], 'Linux');
    expect(uri.queryParameters['logs'], 'System information\n${info.details}');
    expect(info.details, contains('Fedora Linux 43 (Workstation Edition)'));
    expect(info.details, contains('8192 MiB'));
    expect(info.text, isNot(contains('private-id')));
    expect(uri.host, 'go.linwood.dev');
    expect(uri.path, '/butterfly/report');
    expect(
      info.bugReportUri(includeSystemInfo: false).toString(),
      'https://go.linwood.dev/butterfly/report',
    );
  });

  testWidgets('General copies the same details shown before reporting', (
    tester,
  ) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/device_info'),
      (call) async => throw PlatformException(code: 'unavailable'),
    );
    PackageInfo.setMockInitialValues(
      appName: 'Butterfly',
      packageName: 'butterfly',
      version: '2.6.0',
      buildNumber: '212',
      buildSignature: '',
    );
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    final cubit = SettingsCubit(await SharedPreferences.getInstance());
    addTearDown(cubit.close);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') copied = call.arguments['text'];
        return null;
      },
    );
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          localizationsDelegates: const [
            ...AppLocalizations.localizationsDelegates,
            LeapLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsDetailsPage(id: 'general', inView: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy system information'));
    await tester.pumpAndSettle();
    expect(copied, contains('2.6.0'));
    await tester.tap(find.text('Report a bug'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      copied,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
