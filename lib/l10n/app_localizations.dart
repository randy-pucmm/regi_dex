import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @done.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get done;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get back;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @clearFilters.
  ///
  /// In es, this message translates to:
  /// **'Limpiar filtros'**
  String get clearFilters;

  /// No description provided for @homeButton.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get homeButton;

  /// No description provided for @wordmarkSemantics.
  ///
  /// In es, this message translates to:
  /// **'RegiDex, Pokédex Nacional, 1025'**
  String get wordmarkSemantics;

  /// No description provided for @wordmarkSubtitle.
  ///
  /// In es, this message translates to:
  /// **'POKÉDEX NACIONAL · 1 025'**
  String get wordmarkSubtitle;

  /// No description provided for @hubFavorites.
  ///
  /// In es, this message translates to:
  /// **'Favoritos'**
  String get hubFavorites;

  /// No description provided for @hubTrivia.
  ///
  /// In es, this message translates to:
  /// **'Trivia'**
  String get hubTrivia;

  /// No description provided for @hubTeams.
  ///
  /// In es, this message translates to:
  /// **'Equipos'**
  String get hubTeams;

  /// No description provided for @hubCatalog.
  ///
  /// In es, this message translates to:
  /// **'Pokémon'**
  String get hubCatalog;

  /// No description provided for @aboutButton.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get aboutButton;

  /// No description provided for @settings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settings;

  /// No description provided for @settingsTheme.
  ///
  /// In es, this message translates to:
  /// **'Tema Regi'**
  String get settingsTheme;

  /// No description provided for @settingsMode.
  ///
  /// In es, this message translates to:
  /// **'Modo'**
  String get settingsMode;

  /// No description provided for @settingsLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get settingsLight;

  /// No description provided for @settingsDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get settingsDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get settingsLanguage;

  /// No description provided for @settingsData.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get settingsData;

  /// No description provided for @settingsClearImages.
  ///
  /// In es, this message translates to:
  /// **'Borrar caché de imágenes'**
  String get settingsClearImages;

  /// No description provided for @settingsImagesCleared.
  ///
  /// In es, this message translates to:
  /// **'Caché de imágenes borrada'**
  String get settingsImagesCleared;

  /// No description provided for @settingsDebug.
  ///
  /// In es, this message translates to:
  /// **'Depuración'**
  String get settingsDebug;

  /// No description provided for @settingsSimulateOutage.
  ///
  /// In es, this message translates to:
  /// **'Simular API caída'**
  String get settingsSimulateOutage;

  /// No description provided for @connectionSemantics.
  ///
  /// In es, this message translates to:
  /// **'Estado de conexión: {title}. {subtitle}'**
  String connectionSemantics(String title, String subtitle);

  /// No description provided for @statusOnline.
  ///
  /// In es, this message translates to:
  /// **'En línea'**
  String get statusOnline;

  /// No description provided for @statusOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get statusOffline;

  /// No description provided for @statusDown.
  ///
  /// In es, this message translates to:
  /// **'Servicio no disponible'**
  String get statusDown;

  /// No description provided for @statusVerifying.
  ///
  /// In es, this message translates to:
  /// **'Verificando'**
  String get statusVerifying;

  /// No description provided for @statusSyncing.
  ///
  /// In es, this message translates to:
  /// **'Sincronizando'**
  String get statusSyncing;

  /// No description provided for @subtitleOnlineStale.
  ///
  /// In es, this message translates to:
  /// **'Datos remotos · aún sin actualizar'**
  String get subtitleOnlineStale;

  /// No description provided for @subtitleOnline.
  ///
  /// In es, this message translates to:
  /// **'Datos remotos · actualizado {time}'**
  String subtitleOnline(String time);

  /// No description provided for @subtitleOfflineNever.
  ///
  /// In es, this message translates to:
  /// **'Datos locales · sin sincronizar'**
  String get subtitleOfflineNever;

  /// No description provided for @subtitleOffline.
  ///
  /// In es, this message translates to:
  /// **'Datos locales · última sync {time}'**
  String subtitleOffline(String time);

  /// No description provided for @subtitleDown.
  ///
  /// In es, this message translates to:
  /// **'Red activa, API sin respuesta · datos locales'**
  String get subtitleDown;

  /// No description provided for @subtitleVerifying.
  ///
  /// In es, this message translates to:
  /// **'Comprobando la conexión · datos locales'**
  String get subtitleVerifying;

  /// No description provided for @subtitleSyncing.
  ///
  /// In es, this message translates to:
  /// **'En línea · puedes seguir navegando'**
  String get subtitleSyncing;

  /// No description provided for @messageOnline.
  ///
  /// In es, this message translates to:
  /// **'PokéAPI responde y estás viendo datos remotos. Si no hay red, seguirás con los datos locales.'**
  String get messageOnline;

  /// No description provided for @messageOffline.
  ///
  /// In es, this message translates to:
  /// **'Tu dispositivo no tiene conexión. Sigues viendo datos locales y la app se actualiza sola cuando vuelva la red.'**
  String get messageOffline;

  /// No description provided for @messageDown.
  ///
  /// In es, this message translates to:
  /// **'Tu red funciona, pero PokéAPI no responde. Sigues viendo datos locales y la app reintenta sola, sin que hagas nada.'**
  String get messageDown;

  /// No description provided for @messageVerifying.
  ///
  /// In es, this message translates to:
  /// **'Estamos comprobando la conexión con PokéAPI. Puedes seguir navegando con los datos locales.'**
  String get messageVerifying;

  /// No description provided for @messageSyncing.
  ///
  /// In es, this message translates to:
  /// **'Estamos actualizando los datos. Puedes seguir navegando mientras termina.'**
  String get messageSyncing;

  /// No description provided for @rowNetwork.
  ///
  /// In es, this message translates to:
  /// **'Red'**
  String get rowNetwork;

  /// No description provided for @rowData.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get rowData;

  /// No description provided for @rowImages.
  ///
  /// In es, this message translates to:
  /// **'Imágenes'**
  String get rowImages;

  /// No description provided for @rowRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintento'**
  String get rowRetry;

  /// No description provided for @apiAvailable.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get apiAvailable;

  /// No description provided for @dataRemoteStale.
  ///
  /// In es, this message translates to:
  /// **'Remotos · aún sin actualizar'**
  String get dataRemoteStale;

  /// No description provided for @dataRemote.
  ///
  /// In es, this message translates to:
  /// **'Remotos · actualizado {time}'**
  String dataRemote(String time);

  /// No description provided for @dataUpdating.
  ///
  /// In es, this message translates to:
  /// **'Actualizando…'**
  String get dataUpdating;

  /// No description provided for @dataLocalNever.
  ///
  /// In es, this message translates to:
  /// **'Locales · sin sincronizar'**
  String get dataLocalNever;

  /// No description provided for @dataLocal.
  ///
  /// In es, this message translates to:
  /// **'Locales · última sync {time}'**
  String dataLocal(String time);

  /// No description provided for @progressOf.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total}'**
  String progressOf(int done, int total);

  /// No description provided for @indicatorNetwork.
  ///
  /// In es, this message translates to:
  /// **'RED'**
  String get indicatorNetwork;

  /// No description provided for @indicatorData.
  ///
  /// In es, this message translates to:
  /// **'DATOS'**
  String get indicatorData;

  /// No description provided for @networkConnected.
  ///
  /// In es, this message translates to:
  /// **'Red: conectada'**
  String get networkConnected;

  /// No description provided for @networkDisconnected.
  ///
  /// In es, this message translates to:
  /// **'Red: sin conexión'**
  String get networkDisconnected;

  /// No description provided for @apiSemanticsAvailable.
  ///
  /// In es, this message translates to:
  /// **'API: disponible'**
  String get apiSemanticsAvailable;

  /// No description provided for @apiSemanticsOffline.
  ///
  /// In es, this message translates to:
  /// **'API: sin conexión'**
  String get apiSemanticsOffline;

  /// No description provided for @apiSemanticsDown.
  ///
  /// In es, this message translates to:
  /// **'API: sin respuesta'**
  String get apiSemanticsDown;

  /// No description provided for @apiSemanticsVerifying.
  ///
  /// In es, this message translates to:
  /// **'API: verificando'**
  String get apiSemanticsVerifying;

  /// No description provided for @apiSemanticsSyncing.
  ///
  /// In es, this message translates to:
  /// **'API: sincronizando'**
  String get apiSemanticsSyncing;

  /// No description provided for @dataSemanticsRemote.
  ///
  /// In es, this message translates to:
  /// **'Datos: remotos'**
  String get dataSemanticsRemote;

  /// No description provided for @dataSemanticsSyncing.
  ///
  /// In es, this message translates to:
  /// **'Datos: sincronizando'**
  String get dataSemanticsSyncing;

  /// No description provided for @dataSemanticsLocal.
  ///
  /// In es, this message translates to:
  /// **'Datos: locales'**
  String get dataSemanticsLocal;

  /// No description provided for @updatedAt.
  ///
  /// In es, this message translates to:
  /// **'ACT. {time}'**
  String updatedAt(String time);

  /// No description provided for @mobileData.
  ///
  /// In es, this message translates to:
  /// **'datos móviles'**
  String get mobileData;

  /// No description provided for @otherNetwork.
  ///
  /// In es, this message translates to:
  /// **'otra red'**
  String get otherNetwork;

  /// No description provided for @networkActive.
  ///
  /// In es, this message translates to:
  /// **'Activa'**
  String get networkActive;

  /// No description provided for @networkActiveKind.
  ///
  /// In es, this message translates to:
  /// **'Activa ({kind})'**
  String networkActiveKind(String kind);

  /// No description provided for @failureNone.
  ///
  /// In es, this message translates to:
  /// **'Sin respuesta'**
  String get failureNone;

  /// No description provided for @failureTimeout.
  ///
  /// In es, this message translates to:
  /// **'Sin respuesta (timeout)'**
  String get failureTimeout;

  /// No description provided for @failureNetwork.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar'**
  String get failureNetwork;

  /// No description provided for @failureServer.
  ///
  /// In es, this message translates to:
  /// **'Error del servidor (HTTP {code})'**
  String failureServer(int code);

  /// No description provided for @failureRateLimit.
  ///
  /// In es, this message translates to:
  /// **'Límite de llamadas superado'**
  String get failureRateLimit;

  /// No description provided for @failureBudget.
  ///
  /// In es, this message translates to:
  /// **'Cupo de llamadas agotado'**
  String get failureBudget;

  /// No description provided for @failureInvalid.
  ///
  /// In es, this message translates to:
  /// **'Respuesta no válida'**
  String get failureInvalid;

  /// No description provided for @inSeconds.
  ///
  /// In es, this message translates to:
  /// **'en {seconds} s'**
  String inSeconds(int seconds);

  /// No description provided for @inMinutes.
  ///
  /// In es, this message translates to:
  /// **'en {minutes} min'**
  String inMinutes(int minutes);

  /// No description provided for @connectionDetailHint.
  ///
  /// In es, this message translates to:
  /// **'Ver detalle de la conexión'**
  String get connectionDetailHint;

  /// No description provided for @syncNow.
  ///
  /// In es, this message translates to:
  /// **'Sincronizar ahora'**
  String get syncNow;

  /// No description provided for @imageUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Imagen no disponible offline'**
  String get imageUnavailable;

  /// No description provided for @typeSemantics.
  ///
  /// In es, this message translates to:
  /// **'Tipo {type}'**
  String typeSemantics(String type);

  /// No description provided for @moveTypeSpoken.
  ///
  /// In es, this message translates to:
  /// **'tipo {type}'**
  String moveTypeSpoken(String type);

  /// No description provided for @statHp.
  ///
  /// In es, this message translates to:
  /// **'PS'**
  String get statHp;

  /// No description provided for @statAttack.
  ///
  /// In es, this message translates to:
  /// **'ATAQUE'**
  String get statAttack;

  /// No description provided for @statDefense.
  ///
  /// In es, this message translates to:
  /// **'DEFENSA'**
  String get statDefense;

  /// No description provided for @statSpecialAttack.
  ///
  /// In es, this message translates to:
  /// **'AT. ESP.'**
  String get statSpecialAttack;

  /// No description provided for @statSpecialDefense.
  ///
  /// In es, this message translates to:
  /// **'DEF. ESP.'**
  String get statSpecialDefense;

  /// No description provided for @statSpeed.
  ///
  /// In es, this message translates to:
  /// **'VELOCIDAD'**
  String get statSpeed;

  /// No description provided for @statSemantics.
  ///
  /// In es, this message translates to:
  /// **'{stat}: {value} de {max}, {percent} %'**
  String statSemantics(String stat, int value, int max, int percent);

  /// No description provided for @favoritesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes favoritos. Toca el corazón de un Pokémon para guardarlo.'**
  String get favoritesEmpty;

  /// No description provided for @favoriteAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar a favoritos'**
  String get favoriteAdd;

  /// No description provided for @favoriteRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar de favoritos'**
  String get favoriteRemove;

  /// No description provided for @catalogDownloadingTitle.
  ///
  /// In es, this message translates to:
  /// **'Descargando el catálogo…'**
  String get catalogDownloadingTitle;

  /// No description provided for @catalogDownloadingBody.
  ///
  /// In es, this message translates to:
  /// **'La primera vez tarda unos segundos.'**
  String get catalogDownloadingBody;

  /// No description provided for @catalogEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay catálogo'**
  String get catalogEmptyTitle;

  /// No description provided for @catalogEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Conéctate a Internet una vez para descargarlo. Después funciona sin conexión.'**
  String get catalogEmptyBody;

  /// No description provided for @catalogErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No se pudo descargar el catálogo'**
  String get catalogErrorTitle;

  /// No description provided for @catalogErrorBody.
  ///
  /// In es, this message translates to:
  /// **'PokéAPI no respondió. La app lo reintenta sola; también puedes hacerlo ahora.'**
  String get catalogErrorBody;

  /// No description provided for @searching.
  ///
  /// In es, this message translates to:
  /// **'Buscando…'**
  String get searching;

  /// No description provided for @searchingRemote.
  ///
  /// In es, this message translates to:
  /// **'Consultando PokéAPI por «{search}».'**
  String searchingRemote(String search);

  /// No description provided for @resultsArriving.
  ///
  /// In es, this message translates to:
  /// **'Los resultados aparecen a medida que llegan.'**
  String get resultsArriving;

  /// No description provided for @noMatchFilteredSearch.
  ///
  /// In es, this message translates to:
  /// **'Ningún Pokémon con «{search}» cumple los filtros elegidos.'**
  String noMatchFilteredSearch(String search);

  /// No description provided for @noMatchFiltered.
  ///
  /// In es, this message translates to:
  /// **'Ningún Pokémon cumple los filtros elegidos.'**
  String get noMatchFiltered;

  /// No description provided for @noMatchOffline.
  ///
  /// In es, this message translates to:
  /// **'No hay ningún Pokémon descargado con «{search}». Sin conexión solo se busca en lo ya descargado.'**
  String noMatchOffline(String search);

  /// No description provided for @noMatch.
  ///
  /// In es, this message translates to:
  /// **'No hay ningún Pokémon con «{search}». Prueba con otro nombre o con su número nacional.'**
  String noMatch(String search);

  /// No description provided for @noResults.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get noResults;

  /// No description provided for @filtersTitle.
  ///
  /// In es, this message translates to:
  /// **'Filtros y orden'**
  String get filtersTitle;

  /// No description provided for @filtersActive.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Filtros y orden} =1{Filtros y orden, 1 activo} other{Filtros y orden, {count} activos}}'**
  String filtersActive(int count);

  /// No description provided for @removeFilter.
  ///
  /// In es, this message translates to:
  /// **'Quitar {name}'**
  String removeFilter(String name);

  /// No description provided for @availableOffline.
  ///
  /// In es, this message translates to:
  /// **'{available} de {total} disponibles sin conexión'**
  String availableOffline(int available, int total);

  /// No description provided for @sortBy.
  ///
  /// In es, this message translates to:
  /// **'Ordenar por'**
  String get sortBy;

  /// No description provided for @sortNumber.
  ///
  /// In es, this message translates to:
  /// **'Número'**
  String get sortNumber;

  /// No description provided for @sortName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get sortName;

  /// No description provided for @sortBaseTotal.
  ///
  /// In es, this message translates to:
  /// **'Total base'**
  String get sortBaseTotal;

  /// No description provided for @sortAscending.
  ///
  /// In es, this message translates to:
  /// **'Ascendente'**
  String get sortAscending;

  /// No description provided for @sortDescending.
  ///
  /// In es, this message translates to:
  /// **'Descendente'**
  String get sortDescending;

  /// No description provided for @filtersNeedCatalog.
  ///
  /// In es, this message translates to:
  /// **'Los filtros se activan al descargar el catálogo por primera vez.'**
  String get filtersNeedCatalog;

  /// No description provided for @filterType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get filterType;

  /// No description provided for @filterGeneration.
  ///
  /// In es, this message translates to:
  /// **'Generación'**
  String get filterGeneration;

  /// No description provided for @filterEggGroup.
  ///
  /// In es, this message translates to:
  /// **'Grupo huevo'**
  String get filterEggGroup;

  /// No description provided for @filterAbility.
  ///
  /// In es, this message translates to:
  /// **'Habilidad'**
  String get filterAbility;

  /// No description provided for @searchAbility.
  ///
  /// In es, this message translates to:
  /// **'Buscar habilidad'**
  String get searchAbility;

  /// No description provided for @noAbilityMatch.
  ///
  /// In es, this message translates to:
  /// **'Ninguna habilidad coincide.'**
  String get noAbilityMatch;

  /// No description provided for @tooManyMatches.
  ///
  /// In es, this message translates to:
  /// **'Hay {count} coincidencias; escribe más para acotar.'**
  String tooManyMatches(int count);

  /// No description provided for @searchLabel.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre o número'**
  String get searchLabel;

  /// No description provided for @searchHint.
  ///
  /// In es, this message translates to:
  /// **'pika, 25 o #025'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In es, this message translates to:
  /// **'Borrar búsqueda'**
  String get clearSearch;

  /// No description provided for @tileSemantics.
  ///
  /// In es, this message translates to:
  /// **'{name}, número {number}'**
  String tileSemantics(String name, int number);

  /// No description provided for @tileTypes.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{tipo {types}} other{tipos {types}}}'**
  String tileTypes(int count, String types);

  /// No description provided for @and.
  ///
  /// In es, this message translates to:
  /// **'y'**
  String get and;

  /// No description provided for @dexNumber.
  ///
  /// In es, this message translates to:
  /// **'N.º {number}'**
  String dexNumber(String number);

  /// No description provided for @notInCatalog.
  ///
  /// In es, this message translates to:
  /// **'Este Pokémon no está en el catálogo.'**
  String get notInCatalog;

  /// No description provided for @readFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer el Pokémon.'**
  String get readFailed;

  /// No description provided for @female.
  ///
  /// In es, this message translates to:
  /// **'hembra'**
  String get female;

  /// No description provided for @showNormal.
  ///
  /// In es, this message translates to:
  /// **'Ver color normal'**
  String get showNormal;

  /// No description provided for @showShiny.
  ///
  /// In es, this message translates to:
  /// **'Ver shiny'**
  String get showShiny;

  /// No description provided for @showMale.
  ///
  /// In es, this message translates to:
  /// **'Ver macho'**
  String get showMale;

  /// No description provided for @showFemale.
  ///
  /// In es, this message translates to:
  /// **'Ver hembra'**
  String get showFemale;

  /// No description provided for @share.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get share;

  /// No description provided for @shareText.
  ///
  /// In es, this message translates to:
  /// **'{name} ({number}) · Tipo: {types} · RegiDex'**
  String shareText(String name, String number, String types);

  /// No description provided for @formNeedsConnection.
  ///
  /// In es, this message translates to:
  /// **'Esta forma se descarga con conexión.'**
  String get formNeedsConnection;

  /// No description provided for @costumes.
  ///
  /// In es, this message translates to:
  /// **'Disfraces'**
  String get costumes;

  /// No description provided for @height.
  ///
  /// In es, this message translates to:
  /// **'Altura'**
  String get height;

  /// No description provided for @weight.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get weight;

  /// No description provided for @eggGroups.
  ///
  /// In es, this message translates to:
  /// **'Grupos huevo'**
  String get eggGroups;

  /// No description provided for @decimalSeparator.
  ///
  /// In es, this message translates to:
  /// **','**
  String get decimalSeparator;

  /// No description provided for @statsNeedConnection.
  ///
  /// In es, this message translates to:
  /// **'Las estadísticas se descargan con conexión.'**
  String get statsNeedConnection;

  /// No description provided for @hiddenAbility.
  ///
  /// In es, this message translates to:
  /// **'Oculta'**
  String get hiddenAbility;

  /// No description provided for @evolutions.
  ///
  /// In es, this message translates to:
  /// **'Evoluciones'**
  String get evolutions;

  /// No description provided for @doesNotEvolve.
  ///
  /// In es, this message translates to:
  /// **'No evoluciona.'**
  String get doesNotEvolve;

  /// No description provided for @evolutionsNeedConnection.
  ///
  /// In es, this message translates to:
  /// **'Las evoluciones se descargan con conexión.'**
  String get evolutionsNeedConnection;

  /// No description provided for @evolvesBy.
  ///
  /// In es, this message translates to:
  /// **'{name}, evoluciona: {requirement}'**
  String evolvesBy(String name, String requirement);

  /// No description provided for @evolutionLevel.
  ///
  /// In es, this message translates to:
  /// **'Nv. {level}'**
  String evolutionLevel(int level);

  /// No description provided for @evolutionHappiness.
  ///
  /// In es, this message translates to:
  /// **'Felicidad {value}'**
  String evolutionHappiness(int value);

  /// No description provided for @evolutionItem.
  ///
  /// In es, this message translates to:
  /// **'Usar {item}'**
  String evolutionItem(String item);

  /// No description provided for @evolutionTrade.
  ///
  /// In es, this message translates to:
  /// **'Intercambio'**
  String get evolutionTrade;

  /// No description provided for @evolutionDay.
  ///
  /// In es, this message translates to:
  /// **'de día'**
  String get evolutionDay;

  /// No description provided for @evolutionNight.
  ///
  /// In es, this message translates to:
  /// **'de noche'**
  String get evolutionNight;

  /// No description provided for @evolutionLevelUp.
  ///
  /// In es, this message translates to:
  /// **'Subir de nivel'**
  String get evolutionLevelUp;

  /// No description provided for @evolutionOr.
  ///
  /// In es, this message translates to:
  /// **'o'**
  String get evolutionOr;

  /// No description provided for @damageTaken.
  ///
  /// In es, this message translates to:
  /// **'Daño recibido'**
  String get damageTaken;

  /// No description provided for @matchupsNeedCatalog.
  ///
  /// In es, this message translates to:
  /// **'Las debilidades se calculan al descargar el catálogo.'**
  String get matchupsNeedCatalog;

  /// No description provided for @damageSemantics.
  ///
  /// In es, this message translates to:
  /// **'Daño {multiplier} de {types}'**
  String damageSemantics(String multiplier, String types);

  /// No description provided for @moves.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get moves;

  /// No description provided for @movesNeedConnection.
  ///
  /// In es, this message translates to:
  /// **'Los movimientos se descargan con conexión.'**
  String get movesNeedConnection;

  /// No description provided for @noMoves.
  ///
  /// In es, this message translates to:
  /// **'Sin movimientos.'**
  String get noMoves;

  /// No description provided for @noMovesOfKind.
  ///
  /// In es, this message translates to:
  /// **'Sin movimientos de este tipo en este juego.'**
  String get noMovesOfKind;

  /// No description provided for @methodAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get methodAll;

  /// No description provided for @methodLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get methodLevel;

  /// No description provided for @methodMachine.
  ///
  /// In es, this message translates to:
  /// **'MT'**
  String get methodMachine;

  /// No description provided for @methodTutor.
  ///
  /// In es, this message translates to:
  /// **'Tutor'**
  String get methodTutor;

  /// No description provided for @methodEgg.
  ///
  /// In es, this message translates to:
  /// **'Huevo'**
  String get methodEgg;

  /// No description provided for @categoryStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get categoryStatus;

  /// No description provided for @categoryPhysical.
  ///
  /// In es, this message translates to:
  /// **'Físico'**
  String get categoryPhysical;

  /// No description provided for @categorySpecial.
  ///
  /// In es, this message translates to:
  /// **'Especial'**
  String get categorySpecial;

  /// No description provided for @game.
  ///
  /// In es, this message translates to:
  /// **'Juego'**
  String get game;

  /// No description provided for @previousPage.
  ///
  /// In es, this message translates to:
  /// **'Página anterior'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In es, this message translates to:
  /// **'Página siguiente'**
  String get nextPage;

  /// No description provided for @pageOf.
  ///
  /// In es, this message translates to:
  /// **'Página {page} de {total}'**
  String pageOf(int page, int total);

  /// No description provided for @movePower.
  ///
  /// In es, this message translates to:
  /// **'Pot. {power}'**
  String movePower(int power);

  /// No description provided for @moveAccuracy.
  ///
  /// In es, this message translates to:
  /// **'Prec. {accuracy}'**
  String moveAccuracy(int accuracy);

  /// No description provided for @triviaNotEnough.
  ///
  /// In es, this message translates to:
  /// **'Para jugar hacen falta al menos {minimum} Pokémon con imagen guardada y ahora hay {found}. Conéctate un momento para que se descarguen.'**
  String triviaNotEnough(int minimum, int found);

  /// No description provided for @triviaQuestion.
  ///
  /// In es, this message translates to:
  /// **'Pregunta {number} de {total} · {score} pts'**
  String triviaQuestion(int number, int total, int score);

  /// No description provided for @triviaSilhouette.
  ///
  /// In es, this message translates to:
  /// **'Silueta de un Pokémon'**
  String get triviaSilhouette;

  /// No description provided for @triviaCorrect.
  ///
  /// In es, this message translates to:
  /// **'¡Correcto!'**
  String get triviaCorrect;

  /// No description provided for @triviaWas.
  ///
  /// In es, this message translates to:
  /// **'Era {name}'**
  String triviaWas(String name);

  /// No description provided for @triviaPoints.
  ///
  /// In es, this message translates to:
  /// **'{score} puntos'**
  String triviaPoints(int score);

  /// No description provided for @triviaCorrectCount.
  ///
  /// In es, this message translates to:
  /// **'{correct} de {total} correctas'**
  String triviaCorrectCount(int correct, int total);

  /// No description provided for @triviaPlayAgain.
  ///
  /// In es, this message translates to:
  /// **'Jugar otra vez'**
  String get triviaPlayAgain;

  /// No description provided for @triviaBestGames.
  ///
  /// In es, this message translates to:
  /// **'Mejores partidas'**
  String get triviaBestGames;

  /// No description provided for @triviaAchievements.
  ///
  /// In es, this message translates to:
  /// **'Logros'**
  String get triviaAchievements;

  /// No description provided for @triviaNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo'**
  String get triviaNew;

  /// No description provided for @achievementFirstGame.
  ///
  /// In es, this message translates to:
  /// **'Primera partida'**
  String get achievementFirstGame;

  /// No description provided for @achievementFirstGameText.
  ///
  /// In es, this message translates to:
  /// **'Termina una partida.'**
  String get achievementFirstGameText;

  /// No description provided for @achievementStreak5.
  ///
  /// In es, this message translates to:
  /// **'Racha de 5'**
  String get achievementStreak5;

  /// No description provided for @achievementStreak5Text.
  ///
  /// In es, this message translates to:
  /// **'Acierta 5 seguidas en una partida.'**
  String get achievementStreak5Text;

  /// No description provided for @achievementPerfect.
  ///
  /// In es, this message translates to:
  /// **'Partida perfecta'**
  String get achievementPerfect;

  /// No description provided for @achievementPerfectText.
  ///
  /// In es, this message translates to:
  /// **'Acierta todas las preguntas de una partida.'**
  String get achievementPerfectText;

  /// No description provided for @achievementRegiExpert.
  ///
  /// In es, this message translates to:
  /// **'Experto Regi'**
  String get achievementRegiExpert;

  /// No description provided for @achievementRegiExpertText.
  ///
  /// In es, this message translates to:
  /// **'Acierta alguna vez a los 6 Regis.'**
  String get achievementRegiExpertText;

  /// No description provided for @achievementSpeedster.
  ///
  /// In es, this message translates to:
  /// **'Velocista'**
  String get achievementSpeedster;

  /// No description provided for @achievementSpeedsterText.
  ///
  /// In es, this message translates to:
  /// **'Responde en menos de 3 s de media en una partida.'**
  String get achievementSpeedsterText;

  /// No description provided for @achievementMarathon.
  ///
  /// In es, this message translates to:
  /// **'Maratón'**
  String get achievementMarathon;

  /// No description provided for @achievementMarathonText.
  ///
  /// In es, this message translates to:
  /// **'Termina 10 partidas.'**
  String get achievementMarathonText;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
