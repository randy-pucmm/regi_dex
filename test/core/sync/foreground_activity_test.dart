import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/sync/foreground_activity.dart';

void main() {
  test('idle() se completa de inmediato sin actividad', () async {
    final activity = ForegroundActivity();
    expect(activity.isBusy, isFalse);
    await activity.idle();
  });

  test('idle() espera a que terminen todas las llamadas en curso', () async {
    final activity = ForegroundActivity();
    final first = Completer<void>();
    final second = Completer<void>();
    final a = activity.track(() => first.future);
    final b = activity.track(() => second.future);
    var idle = false;
    unawaited(activity.idle().then((_) => idle = true));

    first.complete();
    await a;
    await pumpEventQueue();
    expect(activity.isBusy, isTrue);
    expect(idle, isFalse);

    second.complete();
    await b;
    await pumpEventQueue();
    expect(activity.isBusy, isFalse);
    expect(idle, isTrue);
  });

  test('un error se propaga y libera la cuenta', () async {
    final activity = ForegroundActivity();
    await expectLater(
      activity.track<void>(() async => throw StateError('falló')),
      throwsStateError,
    );
    expect(activity.isBusy, isFalse);
  });
}
