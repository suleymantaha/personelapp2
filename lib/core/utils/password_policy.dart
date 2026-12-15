import 'dart:ui' show Locale;

import 'package:personelapp2/l10n/generated/app_localizations.dart';

class PasswordPolicy {
  static const minimumLength = 12;
  static String get message =>
      lookupAppLocalizations(const Locale('tr')).passwordPolicyMinLengthError;
  static bool isValid(String password) =>
      password.trim().length >= minimumLength;
  static void requireValid(String password) {
    if (!isValid(password)) throw ArgumentError(message);
  }
}
