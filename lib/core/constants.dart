


class AppConstants {
  AppConstants._();

  static const String appName = 'FRESHY';
  static const String author = 'Aslam';




  static const String databaseUrl = 'https://freshy-dcf17-default-rtdb.firebaseio.com';

  /// Firebase Console > Project settings > General > Web API Key
  static const String apiKey = 'AIzaSyBLg3_jQ4bd644tjevXOIT7qvtWEaew6cM';

  /// Firebase Authentication REST API (email + password).
  static const String authUrl = 'https://identitytoolkit.googleapis.com/v1';

  /// Wait this long for the server before we treat it as "offline".
  static const Duration timeout = Duration(seconds: 12);
}

/// Keys used to save data on the phone with SharedPreferences.
class StorageKeys {
  StorageKeys._();

  static const String user = 'user';
  static const String menuCache = 'menu_cache';
  static const String ordersCache = 'orders_cache';
  static const String pendingOrders = 'pending_orders';
  static const String favourites = 'favourites';
  static const String darkMode = 'dark_mode';
}
