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

  /// No description provided for @settingsImagesSize.
  ///
  /// In es, this message translates to:
  /// **'{size} en caché'**
  String settingsImagesSize(String size);

  /// No description provided for @settingsImagesSizeLoading.
  ///
  /// In es, this message translates to:
  /// **'Calculando…'**
  String get settingsImagesSizeLoading;

  /// No description provided for @settingsClearImagesTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar la caché?'**
  String get settingsClearImagesTitle;

  /// No description provided for @settingsClearImagesConfirm.
  ///
  /// In es, this message translates to:
  /// **'Se liberarán {size} de imágenes descargadas. Las imágenes de tus favoritos se conservan y las demás se descargan de nuevo cuando las necesites.'**
  String settingsClearImagesConfirm(String size);

  /// No description provided for @settingsClearImagesAction.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get settingsClearImagesAction;

  /// No description provided for @settingsMobileData.
  ///
  /// In es, this message translates to:
  /// **'Datos móviles en segundo plano'**
  String get settingsMobileData;

  /// No description provided for @settingsBgSprites.
  ///
  /// In es, this message translates to:
  /// **'Sprites en segundo plano'**
  String get settingsBgSprites;

  /// No description provided for @settingsBgArtworks.
  ///
  /// In es, this message translates to:
  /// **'Artworks en segundo plano'**
  String get settingsBgArtworks;

  /// No description provided for @settingsBgPokemonData.
  ///
  /// In es, this message translates to:
  /// **'Datos de Pokémon en segundo plano'**
  String get settingsBgPokemonData;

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

  /// No description provided for @statusPartial.
  ///
  /// In es, this message translates to:
  /// **'Servicio parcial'**
  String get statusPartial;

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

  /// No description provided for @subtitlePartialChampions.
  ///
  /// In es, this message translates to:
  /// **'PokéAPI en línea · Champions sin respuesta'**
  String get subtitlePartialChampions;

  /// No description provided for @subtitlePartialPokeApi.
  ///
  /// In es, this message translates to:
  /// **'Champions en línea · PokéAPI sin respuesta'**
  String get subtitlePartialPokeApi;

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

  /// No description provided for @rowChampions.
  ///
  /// In es, this message translates to:
  /// **'Champions'**
  String get rowChampions;

  /// No description provided for @championsUnknown.
  ///
  /// In es, this message translates to:
  /// **'Sin consultar'**
  String get championsUnknown;

  /// No description provided for @messagePartial.
  ///
  /// In es, this message translates to:
  /// **'Una de las dos fuentes de datos no responde y la otra funciona bien. Sigues viendo los datos guardados y la app reintenta sola, sin que hagas nada.'**
  String get messagePartial;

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

  /// No description provided for @apiSemanticsPartial.
  ///
  /// In es, this message translates to:
  /// **'API: una de las dos fuentes sin respuesta'**
  String get apiSemanticsPartial;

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

  /// No description provided for @searchAction.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get searchAction;

  /// No description provided for @filtersAction.
  ///
  /// In es, this message translates to:
  /// **'Filtros'**
  String get filtersAction;

  /// No description provided for @searchLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre o número'**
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

  /// No description provided for @detailTabInfo.
  ///
  /// In es, this message translates to:
  /// **'Información'**
  String get detailTabInfo;

  /// No description provided for @detailTabBattle.
  ///
  /// In es, this message translates to:
  /// **'Combate'**
  String get detailTabBattle;

  /// No description provided for @detailForms.
  ///
  /// In es, this message translates to:
  /// **'Formas'**
  String get detailForms;

  /// No description provided for @detailData.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get detailData;

  /// No description provided for @formsMega.
  ///
  /// In es, this message translates to:
  /// **'Megaevoluciones'**
  String get formsMega;

  /// No description provided for @formsGigantamax.
  ///
  /// In es, this message translates to:
  /// **'Gigamax'**
  String get formsGigantamax;

  /// No description provided for @formsOther.
  ///
  /// In es, this message translates to:
  /// **'Otras formas'**
  String get formsOther;

  /// No description provided for @movesMethod.
  ///
  /// In es, this message translates to:
  /// **'Método'**
  String get movesMethod;

  /// No description provided for @movesFiltersActive.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Filtros de movimientos} =1{Filtros de movimientos, 1 activo} other{Filtros de movimientos, {count} activos}}'**
  String movesFiltersActive(int count);

  /// No description provided for @detailBattleStats.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas de combate'**
  String get detailBattleStats;

  /// No description provided for @detailMatchups.
  ///
  /// In es, this message translates to:
  /// **'Resistencias y debilidades'**
  String get detailMatchups;

  /// No description provided for @detailAbilities.
  ///
  /// In es, this message translates to:
  /// **'Habilidades'**
  String get detailAbilities;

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

  /// No description provided for @triviaTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Quién es ese Pokémon?'**
  String get triviaTitle;

  /// No description provided for @triviaIntro.
  ///
  /// In es, this message translates to:
  /// **'{questions} preguntas. Adivina el Pokémon por su silueta: tienes {seconds} s en cada una y ganas más puntos mientras más rápido respondas.'**
  String triviaIntro(int questions, int seconds);

  /// No description provided for @triviaStart.
  ///
  /// In es, this message translates to:
  /// **'Iniciar'**
  String get triviaStart;

  /// No description provided for @triviaGo.
  ///
  /// In es, this message translates to:
  /// **'¡Listo!'**
  String get triviaGo;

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

  /// No description provided for @aboutNoChampions.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay datos de Champions descargados.'**
  String get aboutNoChampions;

  /// No description provided for @aboutChampionsDate.
  ///
  /// In es, this message translates to:
  /// **'Datos de Champions del {date}.'**
  String aboutChampionsDate(String date);

  /// No description provided for @aboutSummary.
  ///
  /// In es, this message translates to:
  /// **'Enciclopedia Pokémon con Pokédex offline-first, trivia y un creador de equipos para Pokémon Champions.'**
  String get aboutSummary;

  /// No description provided for @aboutAuthors.
  ///
  /// In es, this message translates to:
  /// **'Proyecto académico sin fines de lucro de Randy A. Germosén y Rafael J. Ramírez.'**
  String get aboutAuthors;

  /// No description provided for @aboutData.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get aboutData;

  /// No description provided for @aboutPokeApi.
  ///
  /// In es, this message translates to:
  /// **'Datos de Pokémon: PokéAPI (https://pokeapi.co).'**
  String get aboutPokeApi;

  /// No description provided for @aboutAssets.
  ///
  /// In es, this message translates to:
  /// **'Imágenes y tipografías'**
  String get aboutAssets;

  /// No description provided for @aboutSprites.
  ///
  /// In es, this message translates to:
  /// **'Sprites de Pokémon, Regis y objetos: repositorio de sprites de PokéAPI.'**
  String get aboutSprites;

  /// No description provided for @aboutTypeIcons.
  ///
  /// In es, this message translates to:
  /// **'Iconos de los tipos: «Pokémon Type SVG Icons», de duiker101 (GitHub).'**
  String get aboutTypeIcons;

  /// No description provided for @aboutFonts.
  ///
  /// In es, this message translates to:
  /// **'Tipografías Chakra Petch y Figtree, con licencia SIL OFL.'**
  String get aboutFonts;

  /// No description provided for @aboutNotice.
  ///
  /// In es, this message translates to:
  /// **'Aviso'**
  String get aboutNotice;

  /// No description provided for @aboutTrademarks.
  ///
  /// In es, this message translates to:
  /// **'Pokémon y sus nombres son marcas de Nintendo, Game Freak y Creatures Inc. RegiDex no está afiliada ni respaldada por ellos.'**
  String get aboutTrademarks;

  /// No description provided for @formatSingles.
  ///
  /// In es, this message translates to:
  /// **'Singles'**
  String get formatSingles;

  /// No description provided for @formatDoubles.
  ///
  /// In es, this message translates to:
  /// **'Dobles'**
  String get formatDoubles;

  /// No description provided for @filterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get filterAll;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @teamUntitled.
  ///
  /// In es, this message translates to:
  /// **'Sin nombre'**
  String get teamUntitled;

  /// No description provided for @teamDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get teamDelete;

  /// No description provided for @teamDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar equipo'**
  String get teamDeleteTitle;

  /// No description provided for @teamDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}»? No se puede deshacer.'**
  String teamDeleteConfirm(String name);

  /// No description provided for @championsDownloading.
  ///
  /// In es, this message translates to:
  /// **'Descargando los datos de Champions…'**
  String get championsDownloading;

  /// No description provided for @championsUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No hay datos de Champions guardados y no se pudieron descargar. Conéctate para poder armar equipos.'**
  String get championsUnavailable;

  /// No description provided for @championsNone.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay datos de Champions.'**
  String get championsNone;

  /// No description provided for @championsStale.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron actualizar los datos de Champions; se usan los guardados.'**
  String get championsStale;

  /// No description provided for @teamCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear'**
  String get teamCreate;

  /// No description provided for @teamImport.
  ///
  /// In es, this message translates to:
  /// **'Importar'**
  String get teamImport;

  /// No description provided for @teamsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes equipos. Toca «Crear» en la barra inferior para armar uno, o «Importar» para pegar uno de Showdown.'**
  String get teamsEmpty;

  /// No description provided for @teamsEmptyFormat.
  ///
  /// In es, this message translates to:
  /// **'No hay equipos de este formato.'**
  String get teamsEmptyFormat;

  /// No description provided for @teamNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo equipo'**
  String get teamNew;

  /// No description provided for @teamNewQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿En qué formato lo vas a usar?'**
  String get teamNewQuestion;

  /// No description provided for @teamSummary.
  ///
  /// In es, this message translates to:
  /// **'{format} · {count} de {max} Pokémon'**
  String teamSummary(String format, int count, int max);

  /// No description provided for @teamActions.
  ///
  /// In es, this message translates to:
  /// **'Acciones de {name}'**
  String teamActions(String name);

  /// No description provided for @teamDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Duplicar'**
  String get teamDuplicate;

  /// No description provided for @teamExport.
  ///
  /// In es, this message translates to:
  /// **'Exportar'**
  String get teamExport;

  /// No description provided for @teamCopySuffix.
  ///
  /// In es, this message translates to:
  /// **'copia'**
  String get teamCopySuffix;

  /// No description provided for @teamNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontró el equipo.'**
  String get teamNotFound;

  /// No description provided for @teamAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get teamAdd;

  /// No description provided for @teamSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get teamSave;

  /// No description provided for @teamEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get teamEdit;

  /// No description provided for @teamMembers.
  ///
  /// In es, this message translates to:
  /// **'Miembros ({count} de {max})'**
  String teamMembers(int count, int max);

  /// No description provided for @teamUnsaved.
  ///
  /// In es, this message translates to:
  /// **'Sin guardar'**
  String get teamUnsaved;

  /// No description provided for @teamSaved.
  ///
  /// In es, this message translates to:
  /// **'Guardado'**
  String get teamSaved;

  /// No description provided for @teamNoMembers.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay Pokémon en este equipo. Usa «Agregar» para sumar el primero.'**
  String get teamNoMembers;

  /// No description provided for @noItem.
  ///
  /// In es, this message translates to:
  /// **'Sin objeto'**
  String get noItem;

  /// No description provided for @noAbility.
  ///
  /// In es, this message translates to:
  /// **'Sin habilidad'**
  String get noAbility;

  /// No description provided for @problemCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 problema} other{{count} problemas}}'**
  String problemCount(int count);

  /// No description provided for @memberSemantics.
  ///
  /// In es, this message translates to:
  /// **'Miembro {slot}, {name}. {subtitle}'**
  String memberSemantics(int slot, String name, String subtitle);

  /// No description provided for @removeMember.
  ///
  /// In es, this message translates to:
  /// **'Quitar a {name}'**
  String removeMember(String name);

  /// No description provided for @teamEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar equipo'**
  String get teamEditTitle;

  /// No description provided for @teamName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del equipo'**
  String get teamName;

  /// No description provided for @teamFormatField.
  ///
  /// In es, this message translates to:
  /// **'Formato del equipo'**
  String get teamFormatField;

  /// No description provided for @accept.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get accept;

  /// No description provided for @teamProblems.
  ///
  /// In es, this message translates to:
  /// **'Problemas del equipo'**
  String get teamProblems;

  /// No description provided for @fixBeforeSave.
  ///
  /// In es, this message translates to:
  /// **'Corrige esto para poder guardar el equipo:'**
  String get fixBeforeSave;

  /// No description provided for @fixBeforeExport.
  ///
  /// In es, this message translates to:
  /// **'Corrige esto para poder exportar el equipo:'**
  String get fixBeforeExport;

  /// No description provided for @understood.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get understood;

  /// No description provided for @unsavedTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambios sin guardar'**
  String get unsavedTitle;

  /// No description provided for @unsavedBody.
  ///
  /// In es, this message translates to:
  /// **'Si sales ahora, se pierden los cambios de este equipo.'**
  String get unsavedBody;

  /// No description provided for @discardChanges.
  ///
  /// In es, this message translates to:
  /// **'Descartar cambios'**
  String get discardChanges;

  /// No description provided for @keepEditing.
  ///
  /// In es, this message translates to:
  /// **'Seguir editando'**
  String get keepEditing;

  /// No description provided for @train.
  ///
  /// In es, this message translates to:
  /// **'Entrenar'**
  String get train;

  /// No description provided for @item.
  ///
  /// In es, this message translates to:
  /// **'Objeto'**
  String get item;

  /// No description provided for @ability.
  ///
  /// In es, this message translates to:
  /// **'Habilidad'**
  String get ability;

  /// No description provided for @nature.
  ///
  /// In es, this message translates to:
  /// **'Naturaleza'**
  String get nature;

  /// No description provided for @natureEffect.
  ///
  /// In es, this message translates to:
  /// **'Efecto'**
  String get natureEffect;

  /// No description provided for @natureNeutral.
  ///
  /// In es, this message translates to:
  /// **'Neutra'**
  String get natureNeutral;

  /// No description provided for @spPlusNature.
  ///
  /// In es, this message translates to:
  /// **'SP + naturaleza'**
  String get spPlusNature;

  /// No description provided for @spRemaining.
  ///
  /// In es, this message translates to:
  /// **'SP restantes: {remaining} de {total}'**
  String spRemaining(int remaining, int total);

  /// No description provided for @shinySpoken.
  ///
  /// In es, this message translates to:
  /// **'variocolor'**
  String get shinySpoken;

  /// No description provided for @memberTypes.
  ///
  /// In es, this message translates to:
  /// **'tipo {types}'**
  String memberTypes(String types);

  /// No description provided for @genderMale.
  ///
  /// In es, this message translates to:
  /// **'Macho'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In es, this message translates to:
  /// **'Hembra'**
  String get genderFemale;

  /// No description provided for @genderNone.
  ///
  /// In es, this message translates to:
  /// **'Sin definir'**
  String get genderNone;

  /// No description provided for @gender.
  ///
  /// In es, this message translates to:
  /// **'Género'**
  String get gender;

  /// No description provided for @nickname.
  ///
  /// In es, this message translates to:
  /// **'Apodo'**
  String get nickname;

  /// No description provided for @nicknameHelp.
  ///
  /// In es, this message translates to:
  /// **'Déjalo vacío para usar el nombre de la especie.'**
  String get nicknameHelp;

  /// No description provided for @nicknameClear.
  ///
  /// In es, this message translates to:
  /// **'Borrar el apodo'**
  String get nicknameClear;

  /// No description provided for @shinyToggle.
  ///
  /// In es, this message translates to:
  /// **'Variocolor (shiny)'**
  String get shinyToggle;

  /// No description provided for @memberNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontró este miembro del equipo.'**
  String get memberNotFound;

  /// No description provided for @usageOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión: aún no hay sugerencias de uso para este Pokémon.'**
  String get usageOffline;

  /// No description provided for @usageSpoken.
  ///
  /// In es, this message translates to:
  /// **'uso {percent}'**
  String usageSpoken(String percent);

  /// No description provided for @chosen.
  ///
  /// In es, this message translates to:
  /// **'elegido'**
  String get chosen;

  /// No description provided for @countOf.
  ///
  /// In es, this message translates to:
  /// **'{count} de {total}'**
  String countOf(int count, int total);

  /// No description provided for @statPoints.
  ///
  /// In es, this message translates to:
  /// **'Puntos de estadística'**
  String get statPoints;

  /// No description provided for @pointsLeft.
  ///
  /// In es, this message translates to:
  /// **'Quedan {remaining} de {total}'**
  String pointsLeft(int remaining, int total);

  /// No description provided for @hiddenAbilityLong.
  ///
  /// In es, this message translates to:
  /// **'Habilidad oculta'**
  String get hiddenAbilityLong;

  /// No description provided for @useTyped.
  ///
  /// In es, this message translates to:
  /// **'Usar «{item}»'**
  String useTyped(String item);

  /// No description provided for @searchItem.
  ///
  /// In es, this message translates to:
  /// **'Buscar o escribir un objeto'**
  String get searchItem;

  /// No description provided for @movesHelp.
  ///
  /// In es, this message translates to:
  /// **'Toca una casilla para elegir un movimiento. Mantén pulsado uno para ver su información.'**
  String get movesHelp;

  /// No description provided for @learnableUnknown.
  ///
  /// In es, this message translates to:
  /// **'Aún no se conocen los movimientos que aprende este Pokémon.'**
  String get learnableUnknown;

  /// No description provided for @noSp.
  ///
  /// In es, this message translates to:
  /// **'Sin SP'**
  String get noSp;

  /// No description provided for @statsHelp.
  ///
  /// In es, this message translates to:
  /// **'Quedan {remaining} de {total} SP (máximo {perStat} por estadística). Toca una estadística para repartirle SP.'**
  String statsHelp(int remaining, int total, int perStat);

  /// No description provided for @statTapHint.
  ///
  /// In es, this message translates to:
  /// **'Toca para repartir SP'**
  String get statTapHint;

  /// No description provided for @popularSpreads.
  ///
  /// In es, this message translates to:
  /// **'Repartos populares'**
  String get popularSpreads;

  /// No description provided for @movePriority.
  ///
  /// In es, this message translates to:
  /// **'Prioridad'**
  String get movePriority;

  /// No description provided for @movePowerLabel.
  ///
  /// In es, this message translates to:
  /// **'Potencia'**
  String get movePowerLabel;

  /// No description provided for @moveAccuracyLabel.
  ///
  /// In es, this message translates to:
  /// **'Precisión'**
  String get moveAccuracyLabel;

  /// No description provided for @moveCategoryLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get moveCategoryLabel;

  /// No description provided for @searchMove.
  ///
  /// In es, this message translates to:
  /// **'Buscar movimiento'**
  String get searchMove;

  /// No description provided for @movesByUsage.
  ///
  /// In es, this message translates to:
  /// **'Los más usados primero. Mantén pulsado para ver su información.'**
  String get movesByUsage;

  /// No description provided for @remove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get remove;

  /// No description provided for @noMoveMatch.
  ///
  /// In es, this message translates to:
  /// **'Ningún movimiento coincide.'**
  String get noMoveMatch;

  /// No description provided for @searchPokemon.
  ///
  /// In es, this message translates to:
  /// **'Buscar Pokémon'**
  String get searchPokemon;

  /// No description provided for @noPokemonMatch.
  ///
  /// In es, this message translates to:
  /// **'Ningún Pokémon coincide.'**
  String get noPokemonMatch;

  /// No description provided for @natureUp.
  ///
  /// In es, this message translates to:
  /// **' (sube un 10 %)'**
  String get natureUp;

  /// No description provided for @natureDown.
  ///
  /// In es, this message translates to:
  /// **' (baja un 10 %)'**
  String get natureDown;

  /// No description provided for @statFinal.
  ///
  /// In es, this message translates to:
  /// **'Final'**
  String get statFinal;

  /// No description provided for @spSemantics.
  ///
  /// In es, this message translates to:
  /// **'Quedan {remaining} SP de {total}. Máximo {perStat} por estadística.'**
  String spSemantics(int remaining, int total, int perStat);

  /// No description provided for @spLeftShort.
  ///
  /// In es, this message translates to:
  /// **'Quedan {remaining} de {total} SP (máximo {perStat} por estadística)'**
  String spLeftShort(int remaining, int total, int perStat);

  /// No description provided for @removeSp.
  ///
  /// In es, this message translates to:
  /// **'Quitar 1 SP de {stat}'**
  String removeSp(String stat);

  /// No description provided for @addSp.
  ///
  /// In es, this message translates to:
  /// **'Añadir 1 SP a {stat}'**
  String addSp(String stat);

  /// No description provided for @moveEmpty.
  ///
  /// In es, this message translates to:
  /// **'Vacío'**
  String get moveEmpty;

  /// No description provided for @moveEmptySemantics.
  ///
  /// In es, this message translates to:
  /// **'{label}. Toca para elegir un movimiento'**
  String moveEmptySemantics(String label);

  /// No description provided for @natureRaises.
  ///
  /// In es, this message translates to:
  /// **'sube con la naturaleza'**
  String get natureRaises;

  /// No description provided for @natureLowers.
  ///
  /// In es, this message translates to:
  /// **'baja con la naturaleza'**
  String get natureLowers;

  /// No description provided for @statGained.
  ///
  /// In es, this message translates to:
  /// **'{gain} ganados con SP y naturaleza'**
  String statGained(int gain);

  /// No description provided for @exportTitle.
  ///
  /// In es, this message translates to:
  /// **'Exportar equipo'**
  String get exportTitle;

  /// No description provided for @showdownText.
  ///
  /// In es, this message translates to:
  /// **'Texto del equipo en formato Showdown'**
  String get showdownText;

  /// No description provided for @copy.
  ///
  /// In es, this message translates to:
  /// **'Copiar'**
  String get copy;

  /// No description provided for @textCopied.
  ///
  /// In es, this message translates to:
  /// **'Texto copiado'**
  String get textCopied;

  /// No description provided for @importNoData.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay datos de Champions para reconocer a los Pokémon.'**
  String get importNoData;

  /// No description provided for @importNothing.
  ///
  /// In es, this message translates to:
  /// **'No se encontró ningún Pokémon en el texto.'**
  String get importNothing;

  /// No description provided for @importTitle.
  ///
  /// In es, this message translates to:
  /// **'Importar equipo'**
  String get importTitle;

  /// No description provided for @importHelp.
  ///
  /// In es, this message translates to:
  /// **'Pega el equipo en formato de Pokémon Showdown.'**
  String get importHelp;

  /// No description provided for @teamText.
  ///
  /// In es, this message translates to:
  /// **'Texto del equipo'**
  String get teamText;

  /// No description provided for @paste.
  ///
  /// In es, this message translates to:
  /// **'Pegar'**
  String get paste;

  /// No description provided for @imported.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Se importó 1 Pokémon.} other{Se importaron {count} Pokémon.}}'**
  String imported(int count);

  /// No description provided for @openTeam.
  ///
  /// In es, this message translates to:
  /// **'Abrir equipo'**
  String get openTeam;

  /// No description provided for @importedTeamName.
  ///
  /// In es, this message translates to:
  /// **'Equipo importado'**
  String get importedTeamName;

  /// No description provided for @warnUnknownPokemon.
  ///
  /// In es, this message translates to:
  /// **'Miembro {slot}: no se reconoce al Pokémon «{value}» y se omitió.'**
  String warnUnknownPokemon(int slot, String value);

  /// No description provided for @warnUnknownNature.
  ///
  /// In es, this message translates to:
  /// **'Miembro {slot}: naturaleza desconocida «{value}»; se usó Hardy.'**
  String warnUnknownNature(int slot, String value);

  /// No description provided for @warnUnknownLine.
  ///
  /// In es, this message translates to:
  /// **'Miembro {slot}: línea no reconocida «{value}».'**
  String warnUnknownLine(int slot, String value);

  /// No description provided for @warnUnknownSpread.
  ///
  /// In es, this message translates to:
  /// **'Miembro {slot}: reparto no reconocido «{value}».'**
  String warnUnknownSpread(int slot, String value);

  /// No description provided for @battleHp.
  ///
  /// In es, this message translates to:
  /// **'PS'**
  String get battleHp;

  /// No description provided for @battleAttack.
  ///
  /// In es, this message translates to:
  /// **'Ataque'**
  String get battleAttack;

  /// No description provided for @battleDefense.
  ///
  /// In es, this message translates to:
  /// **'Defensa'**
  String get battleDefense;

  /// No description provided for @battleSpAttack.
  ///
  /// In es, this message translates to:
  /// **'At. Esp.'**
  String get battleSpAttack;

  /// No description provided for @battleSpDefense.
  ///
  /// In es, this message translates to:
  /// **'Def. Esp.'**
  String get battleSpDefense;

  /// No description provided for @battleSpeed.
  ///
  /// In es, this message translates to:
  /// **'Velocidad'**
  String get battleSpeed;

  /// No description provided for @issueMember.
  ///
  /// In es, this message translates to:
  /// **'Miembro {slot}{who}: {detail}'**
  String issueMember(int slot, String who, String detail);

  /// No description provided for @issueTooManyMembers.
  ///
  /// In es, this message translates to:
  /// **'El equipo tiene {count} Pokémon y el máximo es {max}.'**
  String issueTooManyMembers(int count, int max);

  /// No description provided for @issueUnknownPokemon.
  ///
  /// In es, this message translates to:
  /// **'No está en el plantel de la regulación.'**
  String get issueUnknownPokemon;

  /// No description provided for @issueMissingAbility.
  ///
  /// In es, this message translates to:
  /// **'Falta elegir la habilidad.'**
  String get issueMissingAbility;

  /// No description provided for @issueInvalidAbility.
  ///
  /// In es, this message translates to:
  /// **'«{ability}» no es una habilidad válida para este Pokémon.'**
  String issueInvalidAbility(String ability);

  /// No description provided for @issueTooManyMoves.
  ///
  /// In es, this message translates to:
  /// **'Lleva {count} movimientos y el máximo es {max}.'**
  String issueTooManyMoves(int count, int max);

  /// No description provided for @issueDuplicateMove.
  ///
  /// In es, this message translates to:
  /// **'El movimiento «{move}» está repetido.'**
  String issueDuplicateMove(String move);

  /// No description provided for @issueNotLearnable.
  ///
  /// In es, this message translates to:
  /// **'«{move}» no lo aprende este Pokémon en Champions.'**
  String issueNotLearnable(String move);

  /// No description provided for @issueStatRange.
  ///
  /// In es, this message translates to:
  /// **'{value} SP en {stat}: cada estadística admite de 0 a {max}.'**
  String issueStatRange(int value, String stat, int max);

  /// No description provided for @issueStatTotal.
  ///
  /// In es, this message translates to:
  /// **'Reparte {total} SP y el máximo en total es {max}.'**
  String issueStatTotal(int total, int max);

  /// No description provided for @issueSpeciesClause.
  ///
  /// In es, this message translates to:
  /// **'Cláusula de especie: ya hay uno en el miembro {slot}.'**
  String issueSpeciesClause(int slot);

  /// No description provided for @issueItemClause.
  ///
  /// In es, this message translates to:
  /// **'Cláusula de objeto: «{item}» ya lo lleva el miembro {slot}.'**
  String issueItemClause(String item, int slot);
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
