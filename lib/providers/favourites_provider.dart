import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import 'core_providers.dart';

/// ⭐ Special feature 1: Favourite juices.
/// Holds the ids of favourite juices. Saved on the phone, so it works offline.
class FavouritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() =>
      ref.read(localStorageProvider).getList(StorageKeys.favourites).toSet();

  Future<void> toggle(String juiceId) async {
    final updated = {...state};
    if (updated.contains(juiceId)) {
      updated.remove(juiceId);
    } else {
      updated.add(juiceId);
    }
    state = updated; // UI updates straight away
    await ref
        .read(localStorageProvider)
        .setList(StorageKeys.favourites, updated.toList());
  }
}

final favouritesProvider =
    NotifierProvider<FavouritesNotifier, Set<String>>(FavouritesNotifier.new);
