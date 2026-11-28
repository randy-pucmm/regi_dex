/// Formato de combate de un equipo.
enum TeamFormat {
  singles('Singles'),
  doubles('Doubles');

  const TeamFormat(this.apiName);

  /// Nombre exacto que usa Champions Battle Data en sus rutas.
  final String apiName;

  /// Formato cuyo [apiName] es [name], o null si no existe.
  static TeamFormat? fromApiName(String name) {
    for (final format in values) {
      if (format.apiName == name) return format;
    }
    return null;
  }
}
