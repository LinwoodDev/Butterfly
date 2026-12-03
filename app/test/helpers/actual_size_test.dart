import 'package:butterfly/helpers/actual_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lw_sysapi/lw_sysapi.dart';

void main() {
  test('rounded display dimensions keep uniform canvas proportions', () {
    final metrics = DisplayMetrics(dpiX: 120, dpiY: 122);
    expect(actualSizeZoom(metrics, 2), closeTo(0.63019, 0.00001));
    expect(
      actualSizeZoom(DisplayMetrics(dpiX: 122, dpiY: 120), 2),
      closeTo(0.63019, 0.00001),
    );
  });
}
