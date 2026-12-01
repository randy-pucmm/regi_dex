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
  String settingsImagesSize(String size) {
    return '$size cached';
  }

  @override
  String get settingsImagesSizeLoading => 'Calculating…';

  @override
  String get settingsClearImagesTitle => 'Clear the cache?';

  @override
  String settingsClearImagesConfirm(String size) {
    return 'This frees $size of downloaded images. Your favorites\' images are kept and the rest are downloaded again when you need them.';
  }

  @override
  String get settingsClearImagesAction => 'Clear';

  @override
  String get settingsMobileData => 'Mobile data in the background';

  @override
  String get settingsBgSprites => 'Sprites in the background';

  @override
  String get settingsBgArtworks => 'Artworks in the background';

  @override
  String get settingsBgPokemonData => 'Pokémon data in the background';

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
  String get statusPartial => 'Partial service';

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
  String get subtitlePartialChampions =>
      'PokéAPI online · Champions not responding';

  @override
  String get subtitlePartialPokeApi =>
      'Champions online · PokéAPI not responding';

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
  String get rowChampions => 'Champions';

  @override
  String get championsUnknown => 'Not checked yet';

  @override
  String get messagePartial =>
      'One of the two data sources is not responding and the other works fine. You still see the saved data and the app retries on its own.';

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
  String get apiSemanticsPartial =>
      'API: one of the two sources is not responding';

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
  String get searchAction => 'Search';

  @override
  String get filtersAction => 'Filters';

  @override
  String get searchLabel => 'Name or number';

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
  String get matchupsNeedCatalog =>
      'Weaknesses are calculated once the catalog is downloaded.';

  @override
  String damageSemantics(String multiplier, String types) {
    return '$multiplier damage from $types';
  }

  @override
  String get detailTabInfo => 'Info';

  @override
  String get detailTabBattle => 'Battle';

  @override
  String get detailForms => 'Forms';

  @override
  String get detailData => 'Data';

  @override
  String get formsMega => 'Mega Evolutions';

  @override
  String get formsGigantamax => 'Gigantamax';

  @override
  String get formsOther => 'Other forms';

  @override
  String get movesMethod => 'Method';

  @override
  String movesFiltersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move filters, $count active',
      one: 'Move filters, 1 active',
      zero: 'Move filters',
    );
    return '$_temp0';
  }

  @override
  String get detailBattleStats => 'Battle stats';

  @override
  String get detailMatchups => 'Resistances and weaknesses';

  @override
  String get detailAbilities => 'Abilities';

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
  String get triviaTitle => 'Who\'s that Pokémon?';

  @override
  String triviaIntro(int questions, int seconds) {
    return '$questions questions. Guess the Pokémon from its silhouette: you get $seconds s for each one, and the faster you answer, the more points you earn.';
  }

  @override
  String get triviaStart => 'Start';

  @override
  String get triviaGo => 'Go!';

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

  @override
  String get aboutNoChampions => 'No Champions data downloaded yet.';

  @override
  String aboutChampionsDate(String date) {
    return 'Champions data from $date.';
  }

  @override
  String get aboutSummary =>
      'Pokémon encyclopedia with an offline-first Pokédex, trivia and a team builder for Pokémon Champions.';

  @override
  String get aboutAuthors =>
      'Non-profit academic project by Randy A. Germosén and Rafael J. Ramírez.';

  @override
  String get aboutData => 'Data';

  @override
  String get aboutPokeApi => 'Pokémon data: PokéAPI (https://pokeapi.co).';

  @override
  String get aboutAssets => 'Images and fonts';

  @override
  String get aboutSprites =>
      'Pokémon, Regi and item sprites: PokéAPI sprite repository.';

  @override
  String get aboutTypeIcons =>
      'Type icons: “Pokémon Type SVG Icons” by duiker101 (GitHub).';

  @override
  String get aboutFonts =>
      'Chakra Petch and Figtree fonts, under the SIL OFL license.';

  @override
  String get aboutNotice => 'Disclaimer';

  @override
  String get aboutTrademarks =>
      'Pokémon and its names are trademarks of Nintendo, Game Freak and Creatures Inc. RegiDex is not affiliated with or endorsed by them.';

  @override
  String get formatSingles => 'Singles';

  @override
  String get formatDoubles => 'Doubles';

  @override
  String get filterAll => 'All';

  @override
  String get cancel => 'Cancel';

  @override
  String get teamUntitled => 'Untitled';

  @override
  String get teamDelete => 'Delete';

  @override
  String get teamDeleteTitle => 'Delete team';

  @override
  String teamDeleteConfirm(String name) {
    return 'Delete “$name”? This cannot be undone.';
  }

  @override
  String get championsDownloading => 'Downloading Champions data…';

  @override
  String get championsUnavailable =>
      'There is no saved Champions data and it could not be downloaded. Go online to build teams.';

  @override
  String get championsNone => 'No Champions data yet.';

  @override
  String get championsStale =>
      'Champions data could not be updated; using the saved data.';

  @override
  String get teamCreate => 'Create';

  @override
  String get teamImport => 'Import';

  @override
  String get teamsEmpty =>
      'No teams yet. Tap “Create” in the bottom bar to build one, or “Import” to paste one from Showdown.';

  @override
  String get teamsEmptyFormat => 'There are no teams in this format.';

  @override
  String get teamNew => 'New team';

  @override
  String get teamNewQuestion => 'Which format will you use it in?';

  @override
  String teamSummary(String format, int count, int max) {
    return '$format · $count of $max Pokémon';
  }

  @override
  String teamActions(String name) {
    return 'Actions for $name';
  }

  @override
  String get teamDuplicate => 'Duplicate';

  @override
  String get teamExport => 'Export';

  @override
  String get teamCopySuffix => 'copy';

  @override
  String get teamNotFound => 'Team not found.';

  @override
  String get teamAdd => 'Add';

  @override
  String get teamSave => 'Save';

  @override
  String get teamEdit => 'Edit';

  @override
  String teamMembers(int count, int max) {
    return 'Members ($count of $max)';
  }

  @override
  String get teamUnsaved => 'Unsaved';

  @override
  String get teamSaved => 'Saved';

  @override
  String get teamNoMembers =>
      'This team has no Pokémon yet. Use “Add” to add the first one.';

  @override
  String get noItem => 'No item';

  @override
  String get noAbility => 'No ability';

  @override
  String problemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problems',
      one: '1 problem',
    );
    return '$_temp0';
  }

  @override
  String memberSemantics(int slot, String name, String subtitle) {
    return 'Member $slot, $name. $subtitle';
  }

  @override
  String removeMember(String name) {
    return 'Remove $name';
  }

  @override
  String get teamEditTitle => 'Edit team';

  @override
  String get teamName => 'Team name';

  @override
  String get teamFormatField => 'Team format';

  @override
  String get accept => 'Accept';

  @override
  String get teamProblems => 'Team problems';

  @override
  String get fixBeforeSave => 'Fix this before saving the team:';

  @override
  String get fixBeforeExport => 'Fix this before exporting the team:';

  @override
  String get understood => 'Got it';

  @override
  String get unsavedTitle => 'Unsaved changes';

  @override
  String get unsavedBody =>
      'If you leave now, the changes to this team are lost.';

  @override
  String get discardChanges => 'Discard changes';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get train => 'Train';

  @override
  String get item => 'Item';

  @override
  String get ability => 'Ability';

  @override
  String get nature => 'Nature';

  @override
  String get natureEffect => 'Effect';

  @override
  String get natureNeutral => 'Neutral';

  @override
  String get spPlusNature => 'SP + nature';

  @override
  String spRemaining(int remaining, int total) {
    return 'SP left: $remaining of $total';
  }

  @override
  String get shinySpoken => 'shiny';

  @override
  String memberTypes(String types) {
    return 'type $types';
  }

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderNone => 'Not set';

  @override
  String get gender => 'Gender';

  @override
  String get nickname => 'Nickname';

  @override
  String get nicknameHelp => 'Leave it empty to use the species name.';

  @override
  String get nicknameClear => 'Clear nickname';

  @override
  String get shinyToggle => 'Shiny';

  @override
  String get memberNotFound => 'This team member was not found.';

  @override
  String get usageOffline =>
      'Offline: there are no usage suggestions for this Pokémon yet.';

  @override
  String usageSpoken(String percent) {
    return 'usage $percent';
  }

  @override
  String get chosen => 'selected';

  @override
  String countOf(int count, int total) {
    return '$count of $total';
  }

  @override
  String get statPoints => 'Stat points';

  @override
  String pointsLeft(int remaining, int total) {
    return '$remaining of $total left';
  }

  @override
  String get hiddenAbilityLong => 'Hidden ability';

  @override
  String useTyped(String item) {
    return 'Use “$item”';
  }

  @override
  String get searchItem => 'Search or type an item';

  @override
  String get movesHelp =>
      'Tap a slot to choose a move. Long-press one to see its details.';

  @override
  String get learnableUnknown =>
      'The moves this Pokémon learns are not known yet.';

  @override
  String get noSp => 'No SP';

  @override
  String statsHelp(int remaining, int total, int perStat) {
    return '$remaining of $total SP left (up to $perStat per stat). Tap a stat to assign SP.';
  }

  @override
  String get statTapHint => 'Tap to assign SP';

  @override
  String get popularSpreads => 'Popular spreads';

  @override
  String get movePriority => 'Priority';

  @override
  String get movePowerLabel => 'Power';

  @override
  String get moveAccuracyLabel => 'Accuracy';

  @override
  String get moveCategoryLabel => 'Category';

  @override
  String get searchMove => 'Search move';

  @override
  String get movesByUsage => 'Most used first. Long-press to see details.';

  @override
  String get remove => 'Remove';

  @override
  String get noMoveMatch => 'No move matches.';

  @override
  String get searchPokemon => 'Search Pokémon';

  @override
  String get noPokemonMatch => 'No Pokémon matches.';

  @override
  String get natureUp => ' (up 10%)';

  @override
  String get natureDown => ' (down 10%)';

  @override
  String get statFinal => 'Final';

  @override
  String spSemantics(int remaining, int total, int perStat) {
    return '$remaining SP left of $total. Up to $perStat per stat.';
  }

  @override
  String spLeftShort(int remaining, int total, int perStat) {
    return '$remaining of $total SP left (up to $perStat per stat)';
  }

  @override
  String removeSp(String stat) {
    return 'Remove 1 SP from $stat';
  }

  @override
  String addSp(String stat) {
    return 'Add 1 SP to $stat';
  }

  @override
  String get moveEmpty => 'Empty';

  @override
  String moveEmptySemantics(String label) {
    return '$label. Tap to choose a move';
  }

  @override
  String get natureRaises => 'raised by nature';

  @override
  String get natureLowers => 'lowered by nature';

  @override
  String statGained(int gain) {
    return '$gain gained from SP and nature';
  }

  @override
  String get exportTitle => 'Export team';

  @override
  String get showdownText => 'Team text in Showdown format';

  @override
  String get copy => 'Copy';

  @override
  String get textCopied => 'Text copied';

  @override
  String get importNoData =>
      'There is no Champions data yet to recognize the Pokémon.';

  @override
  String get importNothing => 'No Pokémon was found in the text.';

  @override
  String get importTitle => 'Import team';

  @override
  String get importHelp => 'Paste the team in Pokémon Showdown format.';

  @override
  String get teamText => 'Team text';

  @override
  String get paste => 'Paste';

  @override
  String imported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pokémon imported.',
      one: '1 Pokémon imported.',
    );
    return '$_temp0';
  }

  @override
  String get openTeam => 'Open team';

  @override
  String get importedTeamName => 'Imported team';

  @override
  String warnUnknownPokemon(int slot, String value) {
    return 'Member $slot: unknown Pokémon “$value”, skipped.';
  }

  @override
  String warnUnknownNature(int slot, String value) {
    return 'Member $slot: unknown nature “$value”; Hardy was used.';
  }

  @override
  String warnUnknownLine(int slot, String value) {
    return 'Member $slot: unrecognized line “$value”.';
  }

  @override
  String warnUnknownSpread(int slot, String value) {
    return 'Member $slot: unrecognized spread “$value”.';
  }

  @override
  String get battleHp => 'HP';

  @override
  String get battleAttack => 'Attack';

  @override
  String get battleDefense => 'Defense';

  @override
  String get battleSpAttack => 'Sp. Atk';

  @override
  String get battleSpDefense => 'Sp. Def';

  @override
  String get battleSpeed => 'Speed';

  @override
  String issueMember(int slot, String who, String detail) {
    return 'Member $slot$who: $detail';
  }

  @override
  String issueTooManyMembers(int count, int max) {
    return 'The team has $count Pokémon and the maximum is $max.';
  }

  @override
  String get issueUnknownPokemon => 'Not in the regulation roster.';

  @override
  String get issueMissingAbility => 'No ability chosen.';

  @override
  String issueInvalidAbility(String ability) {
    return '“$ability” is not a valid ability for this Pokémon.';
  }

  @override
  String issueTooManyMoves(int count, int max) {
    return 'It has $count moves and the maximum is $max.';
  }

  @override
  String issueDuplicateMove(String move) {
    return 'The move “$move” is repeated.';
  }

  @override
  String issueNotLearnable(String move) {
    return 'This Pokémon does not learn “$move” in Champions.';
  }

  @override
  String issueStatRange(int value, String stat, int max) {
    return '$value SP in $stat: each stat allows 0 to $max.';
  }

  @override
  String issueStatTotal(int total, int max) {
    return '$total SP assigned and the total maximum is $max.';
  }

  @override
  String issueSpeciesClause(int slot) {
    return 'Species clause: member $slot is already that species.';
  }

  @override
  String issueItemClause(String item, int slot) {
    return 'Item clause: member $slot already holds “$item”.';
  }
}
