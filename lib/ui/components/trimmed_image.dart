import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Los renders de HOME apoyan al Pokémon en el borde de abajo del lienzo; el
/// artwork oficial lo centra. [TrimmedImage] recorta los márgenes y lo centra
/// como el artwork, para que al cambiar de uno a otro no salte.
@immutable
class TrimmedImage extends ImageProvider<TrimmedImage> {
  const TrimmedImage(this.source, {required this.pixels});

  final ImageProvider source;

  /// Lado al que se decodifica [source] antes de recortar (RNF-REN-04).
  final int pixels;

  @override
  Future<TrimmedImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    TrimmedImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(key._load());

  Future<ImageInfo> _load() async {
    final stream = ResizeImage(
      source,
      width: pixels,
      height: pixels,
      policy: ResizeImagePolicy.fit,
    ).resolve(ImageConfiguration.empty);
    final loaded = Completer<ImageInfo>();
    final listener = ImageStreamListener(
      (info, _) {
        if (!loaded.isCompleted) loaded.complete(info);
      },
      onError: (error, stack) {
        if (!loaded.isCompleted) loaded.completeError(error, stack);
      },
    );
    stream.addListener(listener);
    try {
      final info = await loaded.future;
      final trimmed = await centerContent(info.image);
      info.dispose();
      return ImageInfo(image: trimmed);
    } finally {
      stream.removeListener(listener);
    }
  }

  @override
  bool operator ==(Object other) =>
      other is TrimmedImage && other.source == source && other.pixels == pixels;

  @override
  int get hashCode => Object.hash(source, pixels);
}

/// Parte del lienzo que ocupa el lado largo del Pokémon en el artwork oficial.
const artworkContentRatio = .907;

/// Una imagen cuadrada con lo visible de [image] centrado y ocupando
/// [artworkContentRatio]. Si es toda transparente, la misma imagen.
Future<ui.Image> centerContent(ui.Image image) async {
  final data = await image.toByteData();
  if (data == null) return image.clone();
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  var left = image.width, top = image.height, right = 0, bottom = 0;
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      // El brillo casi invisible de los bordes no cuenta.
      if (bytes[(y * image.width + x) * 4 + 3] <= 10) continue;
      left = math.min(left, x);
      top = math.min(top, y);
      right = math.max(right, x + 1);
      bottom = math.max(bottom, y + 1);
    }
  }
  if (right == 0) return image.clone();

  final content = Rect.fromLTRB(
    left.toDouble(),
    top.toDouble(),
    right.toDouble(),
    bottom.toDouble(),
  );
  final side = (content.longestSide / artworkContentRatio).round();
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawImageRect(
    image,
    content,
    // En píxeles enteros, para no emborronar los bordes.
    Offset(
          ((side - content.width) ~/ 2).toDouble(),
          ((side - content.height) ~/ 2).toDouble(),
        ) &
        content.size,
    Paint()..filterQuality = FilterQuality.medium,
  );
  final picture = recorder.endRecording();
  final centered = await picture.toImage(side, side);
  picture.dispose();
  return centered;
}
