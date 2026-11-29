import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android fija la actividad en vertical', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();

    expect(manifest, contains('android:screenOrientation="portrait"'));
  });

  test('iOS solo declara la orientación vertical en iPhone y iPad', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();

    expect(plist, contains('UIInterfaceOrientationPortrait'));
    expect(plist, isNot(contains('LandscapeLeft')));
    expect(plist, isNot(contains('LandscapeRight')));
    expect(plist, isNot(contains('PortraitUpsideDown')));
  });
}
