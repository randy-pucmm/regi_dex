// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get close => 'Close';

  @override
  String get done => 'Done';

  @override
  String get back => 'Back';

  @override
  String get retry => 'Retry';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get homeButton => 'Home';

  @override
  String get wordmarkSemantics => 'RegiDex, National Pokédex, 1025';

  @override
  String get wordmarkSubtitle => 'NATIONAL POKÉDEX · 1,025';

  @override
  String get hubFavorites => 'Favorites';

  @override
  String get hubTrivia => 'Trivia';

  @override
  String get hubTeams => 'Teams';

  @override
  String get hubCatalog => 'Pokémon';

  @override
  String get aboutButton => 'About';

  @override
  String get settings => 'Settings';

  @override
  String get settingsTheme => 'Regi theme';

  @override
  String get settingsMode => 'Mode';

  @override
  String get settingsLight => 'Light';

  @override
  String get settingsDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsClearImages => 'Clear image cache';

  @override
  String get settingsImagesCleared => 'Image cache cleared';

  @override
  String get settingsDebug => 'Debug';

  @override
  String get settingsSimulateOutage => 'Simulate API outage';

  @override
  String connectionSemantics(String title, String subtitle) {
    return 'Connection status: $title. $subtitle';
  }

  @override
  String get statusOnline => 'Online';

  @override
  String get statusOffline => 'Offline';

  @override
  String get statusDown => 'Service unavailable';

  @override
  String get statusVerifying => 'Checking';

  @override
  String get statusSyncing => 'Syncing';

  @override
  String get subtitleOnlineStale => 'Remote data · not updated yet';

  @override
  String subtitleOnline(String time) {
    return 'Remote data · updated $time';
  }

  @override
  String get subtitleOfflineNever => 'Local data · never synced';

  @override
  String subtitleOffline(String time) {
    return 'Local data · last sync $time';
  }

  @override
  String get subtitleDown => 'Network up, API not responding · local data';

  @override
  String get subtitleVerifying => 'Checking the connection · local data';

  @override
  String get subtitleSyncing => 'Online · you can keep browsing';

  @override
  String get messageOnline =>
      'PokéAPI is responding and you are seeing remote data. Without a network you will keep the local data.';

  @override
  String get messageOffline =>
      'Your device is offline. You still see local data and the app updates itself when the network returns.';

  @override
  String get messageDown =>
      'Your network works, but PokéAPI is not responding. You still see local data and the app retries on its own.';

  @override
  String get messageVerifying =>
      'We are checking the connection to PokéAPI. You can keep browsing the local data.';

  @override
  String get messageSyncing =>
      'We are updating the data. You can keep browsing while it finishes.';

  @override
  String get rowNetwork => 'Network';

  @override
  String get rowData => 'Data';

  @override
  String get rowImages => 'Images';

  @override
  String get rowRetry => 'Retry';

  @override
  String get apiAvailable => 'Available';

  @override
  String get dataRemoteStale => 'Remote · not updated yet';

  @override
  String dataRemote(String time) {
    return 'Remote · updated $time';
  }

  @override
  String get dataUpdating => 'Updating…';

  @override
  String get dataLocalNever => 'Local · never synced';

  @override
  String dataLocal(String time) {
    return 'Local · last sync $time';
  }

  @override
  String progressOf(int done, int total) {
    return '$done of $total';
  }

  @override
  String get indicatorNetwork => 'NET';

  @override
  String get indicatorData => 'DATA';

  @override
  String get networkConnected => 'Network: connected';

  @override
  String get networkDisconnected => 'Network: offline';

  @override
  String get apiSemanticsAvailable => 'API: available';

  @override
  String get apiSemanticsOffline => 'API: offline';

  @override
  String get apiSemanticsDown => 'API: not responding';

  @override
  String get apiSemanticsVerifying => 'API: checking';

  @override
  String get apiSemanticsSyncing => 'API: syncing';

  @override
  String get dataSemanticsRemote => 'Data: remote';

  @override
  String get dataSemanticsSyncing => 'Data: syncing';

  @override
  String get dataSemanticsLocal => 'Data: local';

  @override
  String updatedAt(String time) {
    return 'UPD. $time';
  }

  @override
  String get mobileData => 'mobile data';

  @override
  String get otherNetwork => 'other network';

  @override
  String get networkActive => 'Active';

  @override
  String networkActiveKind(String kind) {
    return 'Active ($kind)';
  }

  @override
  String get failureNone => 'No response';

  @override
  String get failureTimeout => 'No response (timeout)';

  @override
  String get failureNetwork => 'Could not connect';

  @override
  String failureServer(int code) {
    return 'Server error (HTTP $code)';
  }

  @override
  String get failureRateLimit => 'Call limit exceeded';

  @override
  String get failureBudget => 'Call quota used up';

  @override
  String get failureInvalid => 'Invalid response';

  @override
  String inSeconds(int seconds) {
    return 'in $seconds s';
  }

  @override
  String inMinutes(int minutes) {
    return 'in $minutes min';
  }

  @override
  String get connectionDetailHint => 'Show connection details';

  @override
  String get syncNow => 'Sync now';

  @override
  String get imageUnavailable => 'Image not available offline';

  @override
  String typeSemantics(String type) {
    return 'Type $type';
  }

  @override
  String moveTypeSpoken(String type) {
    return 'type $type';
  }

  @override
  String get statHp => 'HP';

  @override
  String get statAttack => 'ATTACK';

  @override
  String get statDefense => 'DEFENSE';

  @override
  String get statSpecialAttack => 'SP. ATK';

  @override
  String get statSpecialDefense => 'SP. DEF';

  @override
  String get statSpeed => 'SPEED';

  @override
  String statSemantics(String stat, int value, int max, int percent) {
    return '$stat: $value of $max, $percent%';
  }

  @override
  String get favoritesEmpty =>
      'No favorites yet. Tap a Pokémon\'s heart to save it.';

  @override
  String get favoriteAdd => 'Add to favorites';

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String get catalogDownloadingTitle => 'Downloading the catalog…';

  @override
  String get catalogDownloadingBody => 'The first time takes a few seconds.';

  @override
  String get catalogEmptyTitle => 'No catalog yet';

  @override
  String get catalogEmptyBody =>
      'Connect to the Internet once to download it. After that it works offline.';

  @override
  String get catalogErrorTitle => 'The catalog could not be downloaded';

  @override
  String get catalogErrorBody =>
      'PokéAPI did not respond. The app retries on its own; you can also retry now.';

  @override
  String get searching => 'Searching…';

  @override
  String searchingRemote(String search) {
    return 'Asking PokéAPI for “$search”.';
  }

  @override
  String get resultsArriving => 'Results appear as they arrive.';

  @override
  String noMatchFilteredSearch(String search) {
    return 'No Pokémon matching “$search” fits the chosen filters.';
  }

  @override
  String get noMatchFiltered => 'No Pokémon fits the chosen filters.';

  @override
  String noMatchOffline(String search) {
    return 'No downloaded Pokémon matches “$search”. Offline, only downloaded data is searched.';
  }

  @override
  String noMatch(String search) {
    return 'No Pokémon matches “$search”. Try another name or its national number.';
  }

  @override
  String get noResults => 'No results';

  @override
  String get filtersTitle => 'Filters and sorting';

  @override
  String filtersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filters and sorting, $count active',
      one: 'Filters and sorting, 1 active',
      zero: 'Filters and sorting',
    );
    return '$_temp0';
  }

  @override
  String removeFilter(String name) {
    return 'Remove $name';
  }

  @override
  String availableOffline(int available, int total) {
    return '$available of $total available offline';
  }

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortNumber => 'Number';

  @override
  String get sortName => 'Name';

  @override
  String get sortBaseTotal => 'Base total';

  @override
  String get sortAscending => 'Ascending';

  @override
  String get sortDescending => 'Descending';

  @override
  String get filtersNeedCatalog =>
      'Filters unlock once the catalog is downloaded.';

  @override
  String get filterType => 'Type';

  @override
  String get filterGeneration => 'Generation';

  @override
  String get filterEggGroup => 'Egg group';

  @override
  String get filterAbility => 'Ability';

  @override
  String get searchAbility => 'Search ability';

  @override
  String get noAbilityMatch => 'No ability matches.';

  @override
  String tooManyMatches(int count) {
    return '$count matches; type more to narrow them down.';
  }

  @override
  String get searchLabel => 'Search by name or number';

  @override
  String get searchHint => 'pika, 25 or #025';

  @override
  String get clearSearch => 'Clear search';

  @override
  String tileSemantics(String name, int number) {
    return '$name, number $number';
  }

  @override
  String tileTypes(int count, String types) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'types $types',
      one: 'type $types',
    );
    return '$_temp0';
  }

  @override
  String get and => 'and';

  @override
  String dexNumber(String number) {
    return 'No. $number';
  }

  @override
  String get notInCatalog => 'This Pokémon is not in the catalog.';

  @override
  String get readFailed => 'The Pokémon could not be read.';

  @override
  String get female => 'female';

  @override
  String get showNormal => 'Show normal color';

  @override
  String get showShiny => 'Show shiny';

  @override
  String get showMale => 'Show male';

  @override
  String get showFemale => 'Show female';

  @override
  String get share => 'Share';

  @override
  String shareText(String name, String number, String types) {
    return '$name ($number) · Type: $types · RegiDex';
  }

  @override
  String get formNeedsConnection => 'This form downloads when you are online.';

  @override
  String get costumes => 'Costumes';

  @override
  String get height => 'Height';

  @override
  String get weight => 'Weight';

  @override
  String get eggGroups => 'Egg groups';

  @override
  String get decimalSeparator => '.';

  @override
  String get statsNeedConnection => 'Stats download when you are online.';

  @override
  String get hiddenAbility => 'Hidden';

  @override
  String get evolutions => 'Evolutions';

  @override
  String get doesNotEvolve => 'Does not evolve.';

  @override
  String get evolutionsNeedConnection =>
      'Evolutions download when you are online.';

  @override
  String evolvesBy(String name, String requirement) {
    return '$name, evolves: $requirement';
  }

  @override
  String evolutionLevel(int level) {
    return 'Lv. $level';
  }

  @override
  String evolutionHappiness(int value) {
    return 'Friendship $value';
  }

  @override
  String evolutionItem(String item) {
    return 'Use $item';
  }

  @override
  String get evolutionTrade => 'Trade';

  @override
  String get evolutionDay => 'during the day';

  @override
  String get evolutionNight => 'at night';

  @override
  String get evolutionLevelUp => 'Level up';

  @override
  String get evolutionOr => 'or';

  @override
  String get damageTaken => 'Damage taken';

  @override
  String get matchupsNeedCatalog =>
      'Weaknesses are calculated once the catalog is downloaded.';

  @override
  String damageSemantics(String multiplier, String types) {
    return '$multiplier damage from $types';
  }

  @override
  String get moves => 'Moves';

  @override
  String get movesNeedConnection => 'Moves download when you are online.';

  @override
  String get noMoves => 'No moves.';

  @override
  String get noMovesOfKind => 'No moves of this kind in this game.';

  @override
  String get methodAll => 'All';

  @override
  String get methodLevel => 'Level';

  @override
  String get methodMachine => 'TM';

  @override
  String get methodTutor => 'Tutor';

  @override
  String get methodEgg => 'Egg';

  @override
  String get categoryStatus => 'Status';

  @override
  String get categoryPhysical => 'Physical';

  @override
  String get categorySpecial => 'Special';

  @override
  String get game => 'Game';

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String pageOf(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String movePower(int power) {
    return 'Pow. $power';
  }

  @override
  String moveAccuracy(int accuracy) {
    return 'Acc. $accuracy';
  }

  @override
  String triviaNotEnough(int minimum, int found) {
    return 'You need at least $minimum Pokémon with a saved image to play and there are $found. Go online for a moment so they can download.';
  }

  @override
  String triviaQuestion(int number, int total, int score) {
    return 'Question $number of $total · $score pts';
  }

  @override
  String get triviaSilhouette => 'Pokémon silhouette';

  @override
  String get triviaCorrect => 'Correct!';

  @override
  String triviaWas(String name) {
    return 'It was $name';
  }

  @override
  String triviaPoints(int score) {
    return '$score points';
  }

  @override
  String triviaCorrectCount(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String get triviaPlayAgain => 'Play again';

  @override
  String get triviaBestGames => 'Best games';

  @override
  String get triviaAchievements => 'Achievements';

  @override
  String get triviaNew => 'New';

  @override
  String get achievementFirstGame => 'First game';

  @override
  String get achievementFirstGameText => 'Finish a game.';

  @override
  String get achievementStreak5 => 'Streak of 5';

  @override
  String get achievementStreak5Text => 'Get 5 right in a row in one game.';

  @override
  String get achievementPerfect => 'Perfect game';

  @override
  String get achievementPerfectText =>
      'Answer every question of a game correctly.';

  @override
  String get achievementRegiExpert => 'Regi expert';

  @override
  String get achievementRegiExpertText => 'Guess all 6 Regis at some point.';

  @override
  String get achievementSpeedster => 'Speedster';

  @override
  String get achievementSpeedsterText =>
      'Average under 3 s per answer in a game.';

  @override
  String get achievementMarathon => 'Marathon';

  @override
  String get achievementMarathonText => 'Finish 10 games.';
}
