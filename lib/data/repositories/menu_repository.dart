import '../../core/app_exception.dart';
import '../../core/constants.dart';
import '../models/juice.dart';
import '../services/api_service.dart';
import '../services/local_storage.dart';

/// What getMenu() gives back: the juices, and whether they came from
/// the copy saved on the phone (offline).
class MenuResult {
  final List<Juice> juices;
  final bool fromCache;
  const MenuResult(this.juices, this.fromCache);
}

/// Gets the juice menu.
/// ONLINE : read from Firebase, then save a copy on the phone.
/// OFFLINE: use the copy saved on the phone.
class MenuRepository {
  final ApiService api;
  final LocalStorage storage;
  MenuRepository(this.api, this.storage);

  Future<MenuResult> getMenu() async {
    try {
      final data = await api.get('menu'); // GET /menu.json
      await storage.saveJson(StorageKeys.menuCache, data ?? {});
      return MenuResult(_toJuiceList(data), false);
    } on AppException catch (e) {
      // Only use the saved copy when the problem is "no internet".
      if (!e.isNetworkError) rethrow;

      final saved = storage.readJson(StorageKeys.menuCache);
      if (saved == null) {
        throw const AppException(
            'You are offline and the menu is not saved yet. '
            'Please connect to the internet once.',
            isNetworkError: true);
      }
      return MenuResult(_toJuiceList(saved), true);
    }
  }

  /// CREATE: adds a new juice to the menu. POST /menu.json
  /// Firebase makes a new id for it (like "-Nabc123").
  Future<void> addJuice(Juice juice) async {
    await api.post('menu', juice.toJson());
  }

  /// Firebase gives { "j1": {...}, "j2": {...}}. We make a list of Juice objEcts.
  List<Juice> _toJuiceList(dynamic data) {
    final List<Juice> juices = [];
    if (data is! Map) return juices;

    for (final id in data.keys) {
      final json = Map<String, dynamic>.from(data[id]);
      juices.add(Juice.fromJson(id, json));
    }
    juices.sort((a, b) => a.name.compareTo(b.name)); // A to Z
    return juices;
  }
}
