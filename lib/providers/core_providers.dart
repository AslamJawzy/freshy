import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/services/api_service.dart';
import '../data/services/local_storage.dart';

/// Created in main() and given to Riverpod with overrideWithValue.
final sharedPrefsProvider = Provider<SharedPreferences>(
    (ref) => throw UnimplementedError('Override in main()'));

final httpClientProvider = Provider<http.Client>((ref) => http.Client());

final apiServiceProvider =
    Provider<ApiService>((ref) => ApiService(ref.watch(httpClientProvider)));

final localStorageProvider = Provider<LocalStorage>(
    (ref) => LocalStorage(ref.watch(sharedPrefsProvider)));
