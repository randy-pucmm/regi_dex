import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/orientation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('lockPortrait pide solo la orientación vertical', () async {
    final calls = <Object?>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'SystemChrome.setPreferredOrientations') {
            calls.add(call.arguments);
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await lockPortrait();

    expect(calls.single, ['DeviceOrientation.portraitUp']);
  });
}
