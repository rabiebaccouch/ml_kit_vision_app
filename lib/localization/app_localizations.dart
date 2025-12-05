import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_title': 'ML Kit Vision',
      'about': 'About',
      'settings': 'Settings',
      'home': 'Home',
      'text_recognition': 'Text Recognition',
      'selfie_segmentation': 'Selfie Segmentation',
      'history': 'History',
      'select_image': 'Select Image',
      'take_photo': 'Take Photo',
      'recognized_text': 'Recognized Text',
      'segmented_image': 'Segmented Image',
      'processing': 'Processing...',
      'error': 'Error',
      'success': 'Success',
      'dark_mode': 'Dark Mode',
      'language': 'Language',
      'sound': 'Sound Effects',
      'vibration': 'Vibration',
      'notifications': 'Notifications',
      'clear_history': 'Clear History',
      'about_text': 'ML Kit Vision App\n\nPowers:\n- Text Recognition (OCR)\n- Selfie Segmentation\n\nVersion 1.0.0',
      'no_results': 'No results yet. Start by selecting an ML Kit service.',
      'confirm_delete': 'Are you sure you want to delete this result?',
      'yes': 'Yes',
      'no': 'No',
    },
    'fr': {
      'app_title': 'ML Kit Vision',
      'about': 'À propos',
      'settings': 'Paramètres',
      'home': 'Accueil',
      'text_recognition': 'Reconnaissance de Texte',
      'selfie_segmentation': 'Segmentation de Selfies',
      'history': 'Historique',
      'select_image': 'Sélectionner une Image',
      'take_photo': 'Prendre une Photo',
      'recognized_text': 'Texte Reconnu',
      'segmented_image': 'Image Segmentée',
      'processing': 'Traitement...',
      'error': 'Erreur',
      'success': 'Succès',
      'dark_mode': 'Mode Sombre',
      'language': 'Langue',
      'sound': 'Effets Sonores',
      'vibration': 'Vibration',
      'notifications': 'Notifications',
      'clear_history': 'Effacer l\'Historique',
      'about_text': 'Application ML Kit Vision\n\nCapacités:\n- Reconnaissance de Texte (OCR)\n- Segmentation de Selfies\n\nVersion 1.0.0',
      'no_results': 'Pas encore de résultats. Commencez par sélectionner un service ML Kit.',
      'confirm_delete': 'Êtes-vous sûr de vouloir supprimer ce résultat?',
      'yes': 'Oui',
      'no': 'Non',
    },
    'ar': {
      'app_title': 'ML Kit Vision',
      'about': 'حول',
      'settings': 'الإعدادات',
      'home': 'الرئيسية',
      'text_recognition': 'التعرف على النصوص',
      'selfie_segmentation': 'تقسيم صور السيلفي',
      'history': 'السجل',
      'select_image': 'اختر صورة',
      'take_photo': 'التقط صورة',
      'recognized_text': 'النص المعترف به',
      'segmented_image': 'صورة مقسمة',
      'processing': 'جاري المعالجة...',
      'error': 'خطأ',
      'success': 'نجاح',
      'dark_mode': 'الوضع الليلي',
      'language': 'اللغة',
      'sound': 'المؤثرات الصوتية',
      'vibration': 'الاهتزاز',
      'notifications': 'الإخطارات',
      'clear_history': 'مسح السجل',
      'about_text': 'تطبيق ML Kit Vision\n\nالقدرات:\n- التعرف على النصوص (OCR)\n- تقسيم صور السيلفي\n\nالإصدار 1.0.0',
      'no_results': 'لا توجد نتائج حتى الآن. ابدأ بتحديد خدمة ML Kit.',
      'confirm_delete': 'هل أنت متأكد من حذف هذه النتيجة؟',
      'yes': 'نعم',
      'no': 'لا',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'fr', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    return Future.value(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
