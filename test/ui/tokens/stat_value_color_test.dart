import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/ui/tokens/stat_value_color.dart';

void main() {
  final red = statValueColor(0);
  final green = statValueColor(255);

  test('0 es rojo y el máximo es verde', () {
    expect(red.r, greaterThan(red.g));
    expect(red.r, greaterThan(red.b));
    expect(green.g, greaterThan(green.r));
    expect(green.g, greaterThan(green.b));
  });

  test('la mitad es un amarillo: rojo y verde altos, poco azul', () {
    final mid = statValueColor(127.5);

    expect(mid.r, greaterThan(.8));
    expect(mid.g, greaterThan(.7));
    expect(mid.b, lessThan(.4));
  });

  test(
    'de 0 a la mitad sube el verde y de la mitad al máximo baja el rojo',
    () {
      for (var v = 0; v < 127; v += 5) {
        expect(
          statValueColor(v + 5).g,
          greaterThanOrEqualTo(statValueColor(v).g),
          reason: '$v',
        );
      }
      for (var v = 128; v < 255; v += 5) {
        expect(
          statValueColor(v + 5).r,
          lessThanOrEqualTo(statValueColor(v).r),
          reason: '$v',
        );
      }
    },
  );

  test('los valores fuera de rango se llevan al extremo', () {
    expect(statValueColor(-30), statValueColor(0));
    expect(statValueColor(999), statValueColor(255));
  });

  test('respeta un máximo distinto', () {
    expect(statValueColor(32, max: 32), statValueColor(255));
    expect(statValueColor(16, max: 32), statValueColor(127.5));
  });
}
