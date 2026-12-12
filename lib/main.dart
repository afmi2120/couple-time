import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Zen Maru Gothic',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  runApp(const CoupleTimeApp());
}
