import 'package:flutter_test/flutter_test.dart';
import 'package:pdfrx/pdfrx.dart';

import 'pdf_build_smoke.dart' show checkPdfWorker;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Pdfrx.cacheDirectoryPath = '.';
  test(
    'PDF worker keeps concurrent documents and their edits separate',
    checkPdfWorker,
  );
}
