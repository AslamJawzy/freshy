import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/app_user.dart';
import '../data/repositories/auth_repository.dart';
import 'core_providers.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(
    ref.watch(apiServiceProvider), ref.watch(localStorageProvider)));

/// ViewModel for login state. Value = logged-in user, or null.
class AuthNotifier extends Notifier<AppUser?> {
  @override
  AppUser? build() => ref.read(authRepositoryProvider).getSavedUser();

  Future<void> login(String email, String password) async {
    state = await ref.read(authRepositoryProvider).login(email, password);
  }

  Future<void> register(String name, String email, String password) async {
    state =
        await ref.read(authRepositoryProvider).register(name, email, password);
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = null;
  }
}

final authProvider = NotifierProvider<AuthNotifier, AppUser?>(AuthNotifier.new);
