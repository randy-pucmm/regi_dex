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
  String settingsImagesSize(String size) {
    return '$size en caché';
  }

  @override
  String get settingsImagesSizeLoading => 'Calculando…';

  @override
  String get settingsClearImagesTitle => '¿Borrar la caché?';

  @override
  String settingsClearImagesConfirm(String size) {
    return 'Se liberarán $size de imágenes descargadas. Las imágenes de tus favoritos se conservan y las demás se descargan de nuevo cuando las necesites.';
  }

  @override
  String get settingsClearImagesAction => 'Borrar';

  @override
  String get settingsMobileData => 'Datos móviles en segundo plano';

  @override
  String get settingsBgSprites => 'Sprites en segundo plano';

  @override
  String get settingsBgArtworks => 'Artworks en segundo plano';

  @override
  String get settingsBgPokemonData => 'Datos de Pokémon en segundo plano';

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
  String get statusPartial => 'Servicio parcial';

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
  String get subtitlePartialChampions =>
      'PokéAPI en línea · Champions sin respuesta';

  @override
  String get subtitlePartialPokeApi =>
      'Champions en línea · PokéAPI sin respuesta';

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
  String get rowChampions => 'Champions';

  @override
  String get championsUnknown => 'Sin consultar';

  @override
  String get messagePartial =>
      'Una de las dos fuentes de datos no responde y la otra funciona bien. Sigues viendo los datos guardados y la app reintenta sola, sin que hagas nada.';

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
  String get apiSemanticsPartial => 'API: una de las dos fuentes sin respuesta';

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
  String get searchAction => 'Buscar';

  @override
  String get filtersAction => 'Filtros';

  @override
  String get searchLabel => 'Nombre o número';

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
  String get matchupsNeedCatalog =>
      'Las debilidades se calculan al descargar el catálogo.';

  @override
  String damageSemantics(String multiplier, String types) {
    return 'Daño $multiplier de $types';
  }

  @override
  String get detailTabInfo => 'Información';

  @override
  String get detailTabBattle => 'Combate';

  @override
  String get detailForms => 'Formas';

  @override
  String get detailData => 'Datos';

  @override
  String get formsMega => 'Megaevoluciones';

  @override
  String get formsGigantamax => 'Gigamax';

  @override
  String get formsOther => 'Otras formas';

  @override
  String get movesMethod => 'Método';

  @override
  String movesFiltersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtros de movimientos, $count activos',
      one: 'Filtros de movimientos, 1 activo',
      zero: 'Filtros de movimientos',
    );
    return '$_temp0';
  }

  @override
  String get detailBattleStats => 'Estadísticas de combate';

  @override
  String get detailMatchups => 'Resistencias y debilidades';

  @override
  String get detailAbilities => 'Habilidades';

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
  String get triviaTitle => '¿Quién es ese Pokémon?';

  @override
  String triviaIntro(int questions, int seconds) {
    return '$questions preguntas. Adivina el Pokémon por su silueta: tienes $seconds s en cada una y ganas más puntos mientras más rápido respondas.';
  }

  @override
  String get triviaStart => 'Iniciar';

  @override
  String get triviaGo => '¡Listo!';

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

  @override
  String get aboutNoChampions => 'Aún no hay datos de Champions descargados.';

  @override
  String aboutChampionsDate(String date) {
    return 'Datos de Champions del $date.';
  }

  @override
  String get aboutSummary =>
      'Enciclopedia Pokémon con Pokédex offline-first, trivia y un creador de equipos para Pokémon Champions.';

  @override
  String get aboutAuthors =>
      'Proyecto académico sin fines de lucro de Randy A. Germosén y Rafael J. Ramírez.';

  @override
  String get aboutData => 'Datos';

  @override
  String get aboutPokeApi => 'Datos de Pokémon: PokéAPI (https://pokeapi.co).';

  @override
  String get aboutAssets => 'Imágenes y tipografías';

  @override
  String get aboutSprites =>
      'Sprites de Pokémon, Regis y objetos: repositorio de sprites de PokéAPI.';

  @override
  String get aboutTypeIcons =>
      'Iconos de los tipos: «Pokémon Type SVG Icons», de duiker101 (GitHub).';

  @override
  String get aboutFonts =>
      'Tipografías Chakra Petch y Figtree, con licencia SIL OFL.';

  @override
  String get aboutNotice => 'Aviso';

  @override
  String get aboutTrademarks =>
      'Pokémon y sus nombres son marcas de Nintendo, Game Freak y Creatures Inc. RegiDex no está afiliada ni respaldada por ellos.';

  @override
  String get formatSingles => 'Singles';

  @override
  String get formatDoubles => 'Dobles';

  @override
  String get filterAll => 'Todos';

  @override
  String get cancel => 'Cancelar';

  @override
  String get teamUntitled => 'Sin nombre';

  @override
  String get teamDelete => 'Eliminar';

  @override
  String get teamDeleteTitle => 'Eliminar equipo';

  @override
  String teamDeleteConfirm(String name) {
    return '¿Eliminar «$name»? No se puede deshacer.';
  }

  @override
  String get championsDownloading => 'Descargando los datos de Champions…';

  @override
  String get championsUnavailable =>
      'No hay datos de Champions guardados y no se pudieron descargar. Conéctate para poder armar equipos.';

  @override
  String get championsNone => 'Aún no hay datos de Champions.';

  @override
  String get championsStale =>
      'No se pudieron actualizar los datos de Champions; se usan los guardados.';

  @override
  String get teamCreate => 'Crear';

  @override
  String get teamImport => 'Importar';

  @override
  String get teamsEmpty =>
      'Aún no tienes equipos. Toca «Crear» en la barra inferior para armar uno, o «Importar» para pegar uno de Showdown.';

  @override
  String get teamsEmptyFormat => 'No hay equipos de este formato.';

  @override
  String get teamNew => 'Nuevo equipo';

  @override
  String get teamNewQuestion => '¿En qué formato lo vas a usar?';

  @override
  String teamSummary(String format, int count, int max) {
    return '$format · $count de $max Pokémon';
  }

  @override
  String teamActions(String name) {
    return 'Acciones de $name';
  }

  @override
  String get teamDuplicate => 'Duplicar';

  @override
  String get teamExport => 'Exportar';

  @override
  String get teamCopySuffix => 'copia';

  @override
  String get teamNotFound => 'No se encontró el equipo.';

  @override
  String get teamAdd => 'Agregar';

  @override
  String get teamSave => 'Guardar';

  @override
  String get teamEdit => 'Editar';

  @override
  String teamMembers(int count, int max) {
    return 'Miembros ($count de $max)';
  }

  @override
  String get teamUnsaved => 'Sin guardar';

  @override
  String get teamSaved => 'Guardado';

  @override
  String get teamNoMembers =>
      'Aún no hay Pokémon en este equipo. Usa «Agregar» para sumar el primero.';

  @override
  String get noItem => 'Sin objeto';

  @override
  String get noAbility => 'Sin habilidad';

  @override
  String problemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problemas',
      one: '1 problema',
    );
    return '$_temp0';
  }

  @override
  String memberSemantics(int slot, String name, String subtitle) {
    return 'Miembro $slot, $name. $subtitle';
  }

  @override
  String removeMember(String name) {
    return 'Quitar a $name';
  }

  @override
  String get teamEditTitle => 'Editar equipo';

  @override
  String get teamName => 'Nombre del equipo';

  @override
  String get teamFormatField => 'Formato del equipo';

  @override
  String get accept => 'Aceptar';

  @override
  String get teamProblems => 'Problemas del equipo';

  @override
  String get fixBeforeSave => 'Corrige esto para poder guardar el equipo:';

  @override
  String get fixBeforeExport => 'Corrige esto para poder exportar el equipo:';

  @override
  String get understood => 'Entendido';

  @override
  String get unsavedTitle => 'Cambios sin guardar';

  @override
  String get unsavedBody =>
      'Si sales ahora, se pierden los cambios de este equipo.';

  @override
  String get discardChanges => 'Descartar cambios';

  @override
  String get keepEditing => 'Seguir editando';

  @override
  String get train => 'Entrenar';

  @override
  String get item => 'Objeto';

  @override
  String get ability => 'Habilidad';

  @override
  String get nature => 'Naturaleza';

  @override
  String get natureEffect => 'Efecto';

  @override
  String get natureNeutral => 'Neutra';

  @override
  String get spPlusNature => 'SP + naturaleza';

  @override
  String spRemaining(int remaining, int total) {
    return 'SP restantes: $remaining de $total';
  }

  @override
  String get shinySpoken => 'variocolor';

  @override
  String memberTypes(String types) {
    return 'tipo $types';
  }

  @override
  String get genderMale => 'Macho';

  @override
  String get genderFemale => 'Hembra';

  @override
  String get genderNone => 'Sin definir';

  @override
  String get gender => 'Género';

  @override
  String get nickname => 'Apodo';

  @override
  String get nicknameHelp => 'Déjalo vacío para usar el nombre de la especie.';

  @override
  String get nicknameClear => 'Borrar el apodo';

  @override
  String get shinyToggle => 'Variocolor (shiny)';

  @override
  String get memberNotFound => 'No se encontró este miembro del equipo.';

  @override
  String get usageOffline =>
      'Sin conexión: aún no hay sugerencias de uso para este Pokémon.';

  @override
  String usageSpoken(String percent) {
    return 'uso $percent';
  }

  @override
  String get chosen => 'elegido';

  @override
  String countOf(int count, int total) {
    return '$count de $total';
  }

  @override
  String get statPoints => 'Puntos de estadística';

  @override
  String pointsLeft(int remaining, int total) {
    return 'Quedan $remaining de $total';
  }

  @override
  String get hiddenAbilityLong => 'Habilidad oculta';

  @override
  String useTyped(String item) {
    return 'Usar «$item»';
  }

  @override
  String get searchItem => 'Buscar o escribir un objeto';

  @override
  String get movesHelp =>
      'Toca una casilla para elegir un movimiento. Mantén pulsado uno para ver su información.';

  @override
  String get learnableUnknown =>
      'Aún no se conocen los movimientos que aprende este Pokémon.';

  @override
  String get noSp => 'Sin SP';

  @override
  String statsHelp(int remaining, int total, int perStat) {
    return 'Quedan $remaining de $total SP (máximo $perStat por estadística). Toca una estadística para repartirle SP.';
  }

  @override
  String get statTapHint => 'Toca para repartir SP';

  @override
  String get popularSpreads => 'Repartos populares';

  @override
  String get movePriority => 'Prioridad';

  @override
  String get movePowerLabel => 'Potencia';

  @override
  String get moveAccuracyLabel => 'Precisión';

  @override
  String get moveCategoryLabel => 'Categoría';

  @override
  String get searchMove => 'Buscar movimiento';

  @override
  String get movesByUsage =>
      'Los más usados primero. Mantén pulsado para ver su información.';

  @override
  String get remove => 'Quitar';

  @override
  String get noMoveMatch => 'Ningún movimiento coincide.';

  @override
  String get searchPokemon => 'Buscar Pokémon';

  @override
  String get noPokemonMatch => 'Ningún Pokémon coincide.';

  @override
  String get natureUp => ' (sube un 10 %)';

  @override
  String get natureDown => ' (baja un 10 %)';

  @override
  String get statFinal => 'Final';

  @override
  String spSemantics(int remaining, int total, int perStat) {
    return 'Quedan $remaining SP de $total. Máximo $perStat por estadística.';
  }

  @override
  String spLeftShort(int remaining, int total, int perStat) {
    return 'Quedan $remaining de $total SP (máximo $perStat por estadística)';
  }

  @override
  String removeSp(String stat) {
    return 'Quitar 1 SP de $stat';
  }

  @override
  String addSp(String stat) {
    return 'Añadir 1 SP a $stat';
  }

  @override
  String get moveEmpty => 'Vacío';

  @override
  String moveEmptySemantics(String label) {
    return '$label. Toca para elegir un movimiento';
  }

  @override
  String get natureRaises => 'sube con la naturaleza';

  @override
  String get natureLowers => 'baja con la naturaleza';

  @override
  String statGained(int gain) {
    return '$gain ganados con SP y naturaleza';
  }

  @override
  String get exportTitle => 'Exportar equipo';

  @override
  String get showdownText => 'Texto del equipo en formato Showdown';

  @override
  String get copy => 'Copiar';

  @override
  String get textCopied => 'Texto copiado';

  @override
  String get importNoData =>
      'Aún no hay datos de Champions para reconocer a los Pokémon.';

  @override
  String get importNothing => 'No se encontró ningún Pokémon en el texto.';

  @override
  String get importTitle => 'Importar equipo';

  @override
  String get importHelp => 'Pega el equipo en formato de Pokémon Showdown.';

  @override
  String get teamText => 'Texto del equipo';

  @override
  String get paste => 'Pegar';

  @override
  String imported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se importaron $count Pokémon.',
      one: 'Se importó 1 Pokémon.',
    );
    return '$_temp0';
  }

  @override
  String get openTeam => 'Abrir equipo';

  @override
  String get importedTeamName => 'Equipo importado';

  @override
  String warnUnknownPokemon(int slot, String value) {
    return 'Miembro $slot: no se reconoce al Pokémon «$value» y se omitió.';
  }

  @override
  String warnUnknownNature(int slot, String value) {
    return 'Miembro $slot: naturaleza desconocida «$value»; se usó Hardy.';
  }

  @override
  String warnUnknownLine(int slot, String value) {
    return 'Miembro $slot: línea no reconocida «$value».';
  }

  @override
  String warnUnknownSpread(int slot, String value) {
    return 'Miembro $slot: reparto no reconocido «$value».';
  }

  @override
  String get battleHp => 'PS';

  @override
  String get battleAttack => 'Ataque';

  @override
  String get battleDefense => 'Defensa';

  @override
  String get battleSpAttack => 'At. Esp.';

  @override
  String get battleSpDefense => 'Def. Esp.';

  @override
  String get battleSpeed => 'Velocidad';

  @override
  String issueMember(int slot, String who, String detail) {
    return 'Miembro $slot$who: $detail';
  }

  @override
  String issueTooManyMembers(int count, int max) {
    return 'El equipo tiene $count Pokémon y el máximo es $max.';
  }

  @override
  String get issueUnknownPokemon => 'No está en el plantel de la regulación.';

  @override
  String get issueMissingAbility => 'Falta elegir la habilidad.';

  @override
  String issueInvalidAbility(String ability) {
    return '«$ability» no es una habilidad válida para este Pokémon.';
  }

  @override
  String issueTooManyMoves(int count, int max) {
    return 'Lleva $count movimientos y el máximo es $max.';
  }

  @override
  String issueDuplicateMove(String move) {
    return 'El movimiento «$move» está repetido.';
  }

  @override
  String issueNotLearnable(String move) {
    return '«$move» no lo aprende este Pokémon en Champions.';
  }

  @override
  String issueStatRange(int value, String stat, int max) {
    return '$value SP en $stat: cada estadística admite de 0 a $max.';
  }

  @override
  String issueStatTotal(int total, int max) {
    return 'Reparte $total SP y el máximo en total es $max.';
  }

  @override
  String issueSpeciesClause(int slot) {
    return 'Cláusula de especie: ya hay uno en el miembro $slot.';
  }

  @override
  String issueItemClause(String item, int slot) {
    return 'Cláusula de objeto: «$item» ya lo lleva el miembro $slot.';
  }
}
