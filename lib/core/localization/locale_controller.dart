import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

final localeControllerProvider =
    StateNotifierProvider<LocaleController, Locale?>((ref) {
  return LocaleController();
});

class LocaleController extends StateNotifier<Locale?> {
  LocaleController() : super(const Locale('en'));

  void setLocale(Locale locale) {
    state = locale;
  }

  void toggle() {
    state = state?.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
  }
}
