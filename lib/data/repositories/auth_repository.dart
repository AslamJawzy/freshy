import '../../core/constants.dart';
import '../models/app_user.dart';
import '../services/api_service.dart';
import '../services/local_storage.dart';

/// Login, Register, Logout. Uses Firebase Authentication (REST)
/// and saves the user on the phone so they stay logged in.
class AuthRepository {
  final ApiService api;
  final LocalStorage storage;
  AuthRepository(this.api, this.storage);

  /// The user saved on the phone (null = not logged in).
  AppUser? getSavedUser() {
    final json = storage.readJson(StorageKeys.user);
    if (json is Map) return AppUser.fromJson(Map<String, dynamic>.from(json));
    return null;
  }

  Future<AppUser> register(String name, String email, String password) async {
    // 1. Create the account in Firebase Authentication.
    final result = await api.auth('signUp', email.trim(), password);
    final user = AppUser(
      id: result['localId'],
      name: name.trim(),
      email: result['email'],
    );
    // 2. Save the name in the database: PUT /users/{id}
    await api.put('users/${user.id}', {'name': user.name, 'email': user.email});
    // 3. Remember the user on the phone.
    await storage.saveJson(StorageKeys.user, user.toJson());
    return user;
  }

  Future<AppUser> login(String email, String password) async {
    final result = await api.auth('signInWithPassword', email.trim(), password);
    final String id = result['localId'];
    final String userEmail = result['email'];

    // Read the name we saved at register: GET /users/{id}
    final profile = await api.get('users/$id');
    final name = (profile is Map && profile['name'] != null)
        ? profile['name'].toString()
        : userEmail.split('@').first;

    final user = AppUser(id: id, name: name, email: userEmail);
    await storage.saveJson(StorageKeys.user, user.toJson());
    return user;
  }

  Future<void> logout() => storage.remove(StorageKeys.user);
}
