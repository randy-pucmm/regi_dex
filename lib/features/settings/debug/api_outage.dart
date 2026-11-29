import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ruta que no existe en PokéAPI: con la red activa, la API responde con error.
const outageEndpoint = 'https://graphql.pokeapi.co/__regidex_down__';

/// «Simular API caída» (PA-08, ADR-010). Solo se enciende desde la sección
/// Depuración de Ajustes, que no existe en release.
final apiOutageProvider = NotifierProvider<ApiOutage, bool>(ApiOutage.new);

class ApiOutage extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}
