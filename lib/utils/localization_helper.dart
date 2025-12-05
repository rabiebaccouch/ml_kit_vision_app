import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';

class LocalizationHelper {
  static String translate(BuildContext context, String key) {
    return AppLocalizations.of(context).translate(key);
  }
  
  static String getLanguageName(String languageCode) {
    const languageNames = {
      'en': 'English',
      'fr': 'Français',
      'ar': 'العربية',
    };
    return languageNames[languageCode] ?? languageCode;
  }
  
  static String getLanguageNativeName(String languageCode) {
    const nativeNames = {
      'en': 'English',
      'fr': 'Français',
      'ar': 'العربية',
    };
    return nativeNames[languageCode] ?? languageCode;
  }
  
  static bool isRTL(String languageCode) {
    return languageCode == 'ar';
  }
  
  static TextDirection getTextDirection(String languageCode) {
    return isRTL(languageCode) ? TextDirection.rtl : TextDirection.ltr;
  }
}
