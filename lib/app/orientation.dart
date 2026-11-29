import 'package:flutter/services.dart';

/// Fija la app en vertical: ninguna pantalla se usa en horizontal.
Future<void> lockPortrait() =>
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
