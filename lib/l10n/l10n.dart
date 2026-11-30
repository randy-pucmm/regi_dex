import 'package:flutter/widgets.dart';

import '../features/pokemon/domain/title_case.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension LocalizedNames on AppLocalizations {
  /// La base solo guarda la traducción al español; [name] es el slug en inglés.
  String pick(String name, String? nameEs) =>
      localeName == 'es' ? nameEs ?? name : titleCase(name);
}
