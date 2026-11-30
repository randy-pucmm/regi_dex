import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/ui/components/trimmed_image.dart';

/// Lienzo de 100 × 100 con [content] opaco.
Future<ui.Image> _canvas(Rect? content) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  if (content != null) {
    canvas.drawRect(content, Paint()..color = const Color(0xFFFF0000));
  }
  return recorder.endRecording().toImage(100, 100);
}

/// Rectángulo que ocupa lo opaco.
Future<Rect> _bounds(ui.Image image) async {
  final data = (await image.toByteData())!;
  Rect? found;
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      if (data.getUint8((y * image.width + x) * 4 + 3) <= 10) continue;
      final pixel = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
      found = found?.expandToInclude(pixel) ?? pixel;
    }
  }
  return found!;
}

void main() {
  testWidgets('centra lo que estaba apoyado abajo y le deja el margen del '
      'artwork', (tester) async {
    await tester.runAsync(() async {
      // Como un render de HOME: ancho y pegado al borde de abajo.
      final source = await _canvas(const Rect.fromLTRB(5, 36, 95, 98));

      final result = await centerContent(source);
      final bounds = await _bounds(result);

      expect(result.width, result.height);
      expect(bounds.center.dx, closeTo(result.width / 2, 1));
      expect(bounds.center.dy, closeTo(result.height / 2, 1));
      expect(bounds.width / result.width, closeTo(artworkContentRatio, .01));
      expect(bounds.size, const Size(90, 62));
    });
  });

  testWidgets('una imagen toda transparente queda igual', (tester) async {
    await tester.runAsync(() async {
      final result = await centerContent(await _canvas(null));

      expect((result.width, result.height), (100, 100));
    });
  });
}
