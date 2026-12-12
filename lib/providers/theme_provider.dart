import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import 'core_providers.dart';

/// ⭐ Special feature 2: Dark mode. true = dark, false = light.
class DarkModeNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(localStorageProvider).getBool(StorageKeys.darkMode);

  Future<void> setDarkMode(bool value) async {
    state = value;
    await ref.read(localStorageProvider).setBool(StorageKeys.darkMode, value);
  }
}

final darkModeProvider =
    NotifierProvider<DarkModeNotifier, bool>(DarkModeNotifier.new);
