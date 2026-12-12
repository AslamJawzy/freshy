import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/juice.dart';
import '../data/repositories/menu_repository.dart';
import 'core_providers.dart';

final menuRepositoryProvider = Provider<MenuRepository>((ref) => MenuRepository(
    ref.watch(apiServiceProvider), ref.watch(localStorageProvider)));

/// ViewModel for the menu. AsyncValue = loading / data / error.
class MenuNotifier extends AsyncNotifier<MenuResult> {
  @override
  Future<MenuResult> build() => ref.read(menuRepositoryProvider).getMenu();

  /// Reads the menu again (pull to refresh / Try again button).
  Future<void> refresh() async {
    try {
      state = AsyncData(await ref.read(menuRepositoryProvider).getMenu());
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  /// Saves a new juice in Firebase, then loads the menu again.
  Future<void> addJuice(Juice juice) async {
    await ref.read(menuRepositoryProvider).addJuice(juice);
    await refresh();
  }
}

final menuProvider =
    AsyncNotifierProvider<MenuNotifier, MenuResult>(MenuNotifier.new);

/// Finds one juice by id (or null).
Juice? findJuice(List<Juice> juices, String id) {
  for (final juice in juices) {
    if (juice.id == id) return juice;
  }
  return null;
}
