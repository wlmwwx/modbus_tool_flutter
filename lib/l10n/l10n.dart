import 'package:flutter/material.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Convenient extension to access localizations from BuildContext.
extension L10nExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
