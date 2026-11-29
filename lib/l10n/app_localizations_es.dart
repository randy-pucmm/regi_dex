// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get close => 'Cerrar';

  @override
  String get done => 'Listo';

  @override
  String get back => 'Volver';

  @override
  String get retry => 'Reintentar';

  @override
  String get clearFilters => 'Limpiar filtros';

  @override
  String get homeButton => 'Inicio';

  @override
  String get wordmarkSemantics => 'RegiDex, Pokédex Nacional, 1025';

  @override
  String get wordmarkSubtitle => 'POKÉDEX NACIONAL · 1 025';

  @override
  String get hubFavorites => 'Favoritos';

  @override
  String get hubTrivia => 'Trivia';

  @override
  String get hubTeams => 'Equipos';

  @override
  String get hubCatalog => 'Pokémon';

  @override
  String get aboutButton => 'Acerca de';

  @override
  String get settings => 'Ajustes';

  @override
  String get settingsTheme => 'Tema Regi';

  @override
  String get settingsMode => 'Modo';

  @override
  String get settingsLight => 'Claro';

  @override
  String get settingsDark => 'Oscuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsData => 'Datos';

  @override
  String get settingsClearImages => 'Borrar caché de imágenes';

  @override
  String get settingsImagesCleared => 'Caché de imágenes borrada';

  @override
  String get settingsDebug => 'Depuración';

  @override
  String get settingsSimulateOutage => 'Simular API caída';

  @override
  String connectionSemantics(String title, String subtitle) {
    return 'Estado de conexión: $title. $subtitle';
  }

  @override
  String get statusOnline => 'En línea';

  @override
  String get statusOffline => 'Sin conexión';

  @override
  String get statusDown => 'Servicio no disponible';

  @override
  String get statusVerifying => 'Verificando';

  @override
  String get statusSyncing => 'Sincronizando';

  @override
  String get subtitleOnlineStale => 'Datos remotos · aún sin actualizar';

  @override
  String subtitleOnline(String time) {
    return 'Datos remotos · actualizado $time';
  }

  @override
  String get subtitleOfflineNever => 'Datos locales · sin sincronizar';

  @override
  String subtitleOffline(String time) {
    return 'Datos locales · última sync $time';
  }

  @override
  String get subtitleDown => 'Red activa, API sin respuesta · datos locales';

  @override
  String get subtitleVerifying => 'Comprobando la conexión · datos locales';

  @override
  String get subtitleSyncing => 'En línea · puedes seguir navegando';

  @override
  String get messageOnline =>
      'PokéAPI responde y estás viendo datos remotos. Si no hay red, seguirás con los datos locales.';

  @override
  String get messageOffline =>
      'Tu dispositivo no tiene conexión. Sigues viendo datos locales y la app se actualiza sola cuando vuelva la red.';

  @override
  String get messageDown =>
      'Tu red funciona, pero PokéAPI no responde. Sigues viendo datos locales y la app reintenta sola, sin que hagas nada.';

  @override
  String get messageVerifying =>
      'Estamos comprobando la conexión con PokéAPI. Puedes seguir navegando con los datos locales.';

  @override
  String get messageSyncing =>
      'Estamos actualizando los datos. Puedes seguir navegando mientras termina.';

  @override
  String get rowNetwork => 'Red';

  @override
  String get rowData => 'Datos';

  @override
  String get rowImages => 'Imágenes';

  @override
  String get rowRetry => 'Reintento';

  @override
  String get apiAvailable => 'Disponible';

  @override
  String get dataRemoteStale => 'Remotos · aún sin actualizar';

  @override
  String dataRemote(String time) {
    return 'Remotos · actualizado $time';
  }

  @override
  String get dataUpdating => 'Actualizando…';

  @override
  String get dataLocalNever => 'Locales · sin sincronizar';

  @override
  String dataLocal(String time) {
    return 'Locales · última sync $time';
  }

  @override
  String progressOf(int done, int total) {
    return '$done de $total';
  }

  @override
  String get indicatorNetwork => 'RED';

  @override
  String get indicatorData => 'DATOS';

  @override
  String get networkConnected => 'Red: conectada';

  @override
  String get networkDisconnected => 'Red: sin conexión';

  @override
  String get apiSemanticsAvailable => 'API: disponible';

  @override
  String get apiSemanticsOffline => 'API: sin conexión';

  @override
  String get apiSemanticsDown => 'API: sin respuesta';

  @override
  String get apiSemanticsVerifying => 'API: verificando';

  @override
  String get apiSemanticsSyncing => 'API: sincronizando';

  @override
  String get dataSemanticsRemote => 'Datos: remotos';

  @override
  String get dataSemanticsSyncing => 'Datos: sincronizando';

  @override
  String get dataSemanticsLocal => 'Datos: locales';

  @override
  String updatedAt(String time) {
    return 'ACT. $time';
  }

  @override
  String get mobileData => 'datos móviles';

  @override
  String get otherNetwork => 'otra red';

  @override
  String get networkActive => 'Activa';

  @override
  String networkActiveKind(String kind) {
    return 'Activa ($kind)';
  }

  @override
  String get failureNone => 'Sin respuesta';

  @override
  String get failureTimeout => 'Sin respuesta (timeout)';

  @override
  String get failureNetwork => 'No se pudo conectar';

  @override
  String failureServer(int code) {
    return 'Error del servidor (HTTP $code)';
  }

  @override
  String get failureRateLimit => 'Límite de llamadas superado';

  @override
  String get failureBudget => 'Cupo de llamadas agotado';

  @override
  String get failureInvalid => 'Respuesta no válida';

  @override
  String inSeconds(int seconds) {
    return 'en $seconds s';
  }

  @override
  String inMinutes(int minutes) {
    return 'en $minutes min';
  }

  @override
  String get connectionDetailHint => 'Ver detalle de la conexión';

  @override
  String get syncNow => 'Sincronizar ahora';

  @override
  String get imageUnavailable => 'Imagen no disponible offline';

  @override
  String typeSemantics(String type) {
    return 'Tipo $type';
  }

  @override
  String moveTypeSpoken(String type) {
    return 'tipo $type';
  }

  @override
  String get statHp => 'PS';

  @override
  String get statAttack => 'ATAQUE';

  @override
  String get statDefense => 'DEFENSA';

  @override
  String get statSpecialAttack => 'AT. ESP.';

  @override
  String get statSpecialDefense => 'DEF. ESP.';

  @override
  String get statSpeed => 'VELOCIDAD';

  @override
  String statSemantics(String stat, int value, int max, int percent) {
    return '$stat: $value de $max, $percent %';
  }

  @override
  String get favoritesEmpty =>
      'Aún no tienes favoritos. Toca el corazón de un Pokémon para guardarlo.';

  @override
  String get favoriteAdd => 'Agregar a favoritos';

  @override
  String get favoriteRemove => 'Quitar de favoritos';

  @override
  String get catalogDownloadingTitle => 'Descargando el catálogo…';

  @override
  String get catalogDownloadingBody => 'La primera vez tarda unos segundos.';

  @override
  String get catalogEmptyTitle => 'Aún no hay catálogo';

  @override
  String get catalogEmptyBody =>
      'Conéctate a Internet una vez para descargarlo. Después funciona sin conexión.';

  @override
  String get catalogErrorTitle => 'No se pudo descargar el catálogo';

  @override
  String get catalogErrorBody =>
      'PokéAPI no respondió. La app lo reintenta sola; también puedes hacerlo ahora.';

  @override
  String get searching => 'Buscando…';

  @override
  String searchingRemote(String search) {
    return 'Consultando PokéAPI por «$search».';
  }

  @override
  String get resultsArriving => 'Los resultados aparecen a medida que llegan.';

  @override
  String noMatchFilteredSearch(String search) {
    return 'Ningún Pokémon con «$search» cumple los filtros elegidos.';
  }

  @override
  String get noMatchFiltered => 'Ningún Pokémon cumple los filtros elegidos.';

  @override
  String noMatchOffline(String search) {
    return 'No hay ningún Pokémon descargado con «$search». Sin conexión solo se busca en lo ya descargado.';
  }

  @override
  String noMatch(String search) {
    return 'No hay ningún Pokémon con «$search». Prueba con otro nombre o con su número nacional.';
  }

  @override
  String get noResults => 'Sin resultados';

  @override
  String get filtersTitle => 'Filtros y orden';

  @override
  String filtersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtros y orden, $count activos',
      one: 'Filtros y orden, 1 activo',
      zero: 'Filtros y orden',
    );
    return '$_temp0';
  }

  @override
  String removeFilter(String name) {
    return 'Quitar $name';
  }

  @override
  String availableOffline(int available, int total) {
    return '$available de $total disponibles sin conexión';
  }

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get sortNumber => 'Número';

  @override
  String get sortName => 'Nombre';

  @override
  String get sortBaseTotal => 'Total base';

  @override
  String get sortAscending => 'Ascendente';

  @override
  String get sortDescending => 'Descendente';

  @override
  String get filtersNeedCatalog =>
      'Los filtros se activan al descargar el catálogo por primera vez.';

  @override
  String get filterType => 'Tipo';

  @override
  String get filterGeneration => 'Generación';

  @override
  String get filterEggGroup => 'Grupo huevo';

  @override
  String get filterAbility => 'Habilidad';

  @override
  String get searchAbility => 'Buscar habilidad';

  @override
  String get noAbilityMatch => 'Ninguna habilidad coincide.';

  @override
  String tooManyMatches(int count) {
    return 'Hay $count coincidencias; escribe más para acotar.';
  }

  @override
  String get searchLabel => 'Buscar por nombre o número';

  @override
  String get searchHint => 'pika, 25 o #025';

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String tileSemantics(String name, int number) {
    return '$name, número $number';
  }

  @override
  String tileTypes(int count, String types) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tipos $types',
      one: 'tipo $types',
    );
    return '$_temp0';
  }

  @override
  String get and => 'y';

  @override
  String dexNumber(String number) {
    return 'N.º $number';
  }

  @override
  String get notInCatalog => 'Este Pokémon no está en el catálogo.';

  @override
  String get readFailed => 'No se pudo leer el Pokémon.';

  @override
  String get female => 'hembra';

  @override
  String get showNormal => 'Ver color normal';

  @override
  String get showShiny => 'Ver shiny';

  @override
  String get showMale => 'Ver macho';

  @override
  String get showFemale => 'Ver hembra';

  @override
  String get share => 'Compartir';

  @override
  String shareText(String name, String number, String types) {
    return '$name ($number) · Tipo: $types · RegiDex';
  }

  @override
  String get formNeedsConnection => 'Esta forma se descarga con conexión.';

  @override
  String get costumes => 'Disfraces';

  @override
  String get height => 'Altura';

  @override
  String get weight => 'Peso';

  @override
  String get eggGroups => 'Grupos huevo';

  @override
  String get decimalSeparator => ',';

  @override
  String get statsNeedConnection =>
      'Las estadísticas se descargan con conexión.';

  @override
  String get hiddenAbility => 'Oculta';

  @override
  String get evolutions => 'Evoluciones';

  @override
  String get doesNotEvolve => 'No evoluciona.';

  @override
  String get evolutionsNeedConnection =>
      'Las evoluciones se descargan con conexión.';

  @override
  String evolvesBy(String name, String requirement) {
    return '$name, evoluciona: $requirement';
  }

  @override
  String evolutionLevel(int level) {
    return 'Nv. $level';
  }

  @override
  String evolutionHappiness(int value) {
    return 'Felicidad $value';
  }

  @override
  String evolutionItem(String item) {
    return 'Usar $item';
  }

  @override
  String get evolutionTrade => 'Intercambio';

  @override
  String get evolutionDay => 'de día';

  @override
  String get evolutionNight => 'de noche';

  @override
  String get evolutionLevelUp => 'Subir de nivel';

  @override
  String get evolutionOr => 'o';

  @override
  String get damageTaken => 'Daño recibido';

  @override
  String get matchupsNeedCatalog =>
      'Las debilidades se calculan al descargar el catálogo.';

  @override
  String damageSemantics(String multiplier, String types) {
    return 'Daño $multiplier de $types';
  }

  @override
  String get moves => 'Movimientos';

  @override
  String get movesNeedConnection =>
      'Los movimientos se descargan con conexión.';

  @override
  String get noMoves => 'Sin movimientos.';

  @override
  String get noMovesOfKind => 'Sin movimientos de este tipo en este juego.';

  @override
  String get methodAll => 'Todos';

  @override
  String get methodLevel => 'Nivel';

  @override
  String get methodMachine => 'MT';

  @override
  String get methodTutor => 'Tutor';

  @override
  String get methodEgg => 'Huevo';

  @override
  String get categoryStatus => 'Estado';

  @override
  String get categoryPhysical => 'Físico';

  @override
  String get categorySpecial => 'Especial';

  @override
  String get game => 'Juego';

  @override
  String get previousPage => 'Página anterior';

  @override
  String get nextPage => 'Página siguiente';

  @override
  String pageOf(int page, int total) {
    return 'Página $page de $total';
  }

  @override
  String movePower(int power) {
    return 'Pot. $power';
  }

  @override
  String moveAccuracy(int accuracy) {
    return 'Prec. $accuracy';
  }

  @override
  String triviaNotEnough(int minimum, int found) {
    return 'Para jugar hacen falta al menos $minimum Pokémon con imagen guardada y ahora hay $found. Conéctate un momento para que se descarguen.';
  }

  @override
  String triviaQuestion(int number, int total, int score) {
    return 'Pregunta $number de $total · $score pts';
  }

  @override
  String get triviaSilhouette => 'Silueta de un Pokémon';

  @override
  String get triviaCorrect => '¡Correcto!';

  @override
  String triviaWas(String name) {
    return 'Era $name';
  }

  @override
  String triviaPoints(int score) {
    return '$score puntos';
  }

  @override
  String triviaCorrectCount(int correct, int total) {
    return '$correct de $total correctas';
  }

  @override
  String get triviaPlayAgain => 'Jugar otra vez';

  @override
  String get triviaBestGames => 'Mejores partidas';

  @override
  String get triviaAchievements => 'Logros';

  @override
  String get triviaNew => 'Nuevo';

  @override
  String get achievementFirstGame => 'Primera partida';

  @override
  String get achievementFirstGameText => 'Termina una partida.';

  @override
  String get achievementStreak5 => 'Racha de 5';

  @override
  String get achievementStreak5Text => 'Acierta 5 seguidas en una partida.';

  @override
  String get achievementPerfect => 'Partida perfecta';

  @override
  String get achievementPerfectText =>
      'Acierta todas las preguntas de una partida.';

  @override
  String get achievementRegiExpert => 'Experto Regi';

  @override
  String get achievementRegiExpertText => 'Acierta alguna vez a los 6 Regis.';

  @override
  String get achievementSpeedster => 'Velocista';

  @override
  String get achievementSpeedsterText =>
      'Responde en menos de 3 s de media en una partida.';

  @override
  String get achievementMarathon => 'Maratón';

  @override
  String get achievementMarathonText => 'Termina 10 partidas.';
}
