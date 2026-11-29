import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/ui/components/cached_sprite.dart';

import '../../helpers/fake_image_cache.dart';
import '../../helpers/ui_test_helpers.dart';

const _fallback = Icon(Icons.circle, key: Key('respaldo'));

Widget _sprite({
  String? url = 'https://img.test/a.png',
  FakeImageCache? cache,
  String? label,
  double size = 32,
}) => CachedSprite(
  url: url,
  size: size,
  cacheManager: cache ?? FakeImageCache(),
  label: label,
  fallback: _fallback,
);

/// Anota las URL que se piden a la caché.
class _RecordingCache extends FakeImageCache {
  _RecordingCache(this.requested);

  final List<String> requested;

  @override
  Stream<FileResponse> getImageFile(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
    int? maxHeight,
    int? maxWidth,
  }) {
    requested.add(url);
    return super.getImageFile(
      url,
      key: key,
      headers: headers,
      withProgress: withProgress,
      maxHeight: maxHeight,
      maxWidth: maxWidth,
    );
  }

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) {
    requested.add(url);
    return super.getFileStream(
      url,
      key: key,
      headers: headers,
      withProgress: withProgress,
    );
  }
}

void main() {
  testWidgets('mientras carga se ve el respaldo', (tester) async {
    await tester.pumpWidget(regiHost(_sprite()));

    expect(find.byKey(const Key('respaldo')), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsOneWidget);
  });

  testWidgets('sin red ni copia se queda el respaldo, sin error', (
    tester,
  ) async {
    final cache = FakeImageCache(() => Stream.error(Exception('sin red')));
    await tester.pumpWidget(regiHost(_sprite(cache: cache)));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('respaldo')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sin URL muestra el respaldo y no pide nada a la red', (
    tester,
  ) async {
    await tester.pumpWidget(regiHost(_sprite(url: null)));

    expect(find.byKey(const Key('respaldo')), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets('decodifica al tamaño en pantalla y sin suavizar el pixel art', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(regiHost(_sprite(size: 40)));

    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.memCacheWidth, 120);
    expect(image.filterQuality, FilterQuality.none);
    expect(image.width, 40);
    expect(image.height, 40);
  });

  testWidgets('con reducir movimiento no hay fundido', (tester) async {
    reduceMotion(tester);
    await tester.pumpWidget(regiHost(_sprite()));

    expect(
      tester
          .widget<CachedNetworkImage>(find.byType(CachedNetworkImage))
          .fadeInDuration,
      Duration.zero,
    );
  });

  testWidgets('con etiqueta se anuncia como imagen; sin ella es decorativa', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(regiHost(_sprite(label: 'Life Orb')));
    expect(find.bySemanticsLabel('Life Orb'), findsOneWidget);

    await tester.pumpWidget(regiHost(_sprite()));
    expect(find.bySemanticsLabel('Life Orb'), findsNothing);
    handle.dispose();
  });

  testWidgets('ocupa exactamente el tamaño pedido', (tester) async {
    await tester.pumpWidget(regiHost(_sprite(size: 36)));

    expect(tester.getSize(find.byType(CachedSprite)), const Size(36, 36));
  });

  testWidgets('pide la imagen al gestor de caché de la app', (tester) async {
    final requested = <String>[];
    // Una URL propia: la caché de imágenes de Flutter es global y recuerda las
    // que ya pidieron otras pruebas.
    const url = 'https://img.test/solo-esta-prueba.png';
    await tester.pumpWidget(
      regiHost(_sprite(url: url, cache: _RecordingCache(requested))),
    );
    await tester.pump();

    expect(requested, [url]);
  });
}
