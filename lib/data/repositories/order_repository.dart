import '../../core/app_exception.dart';
import '../../core/constants.dart';
import '../models/juice_order.dart';
import '../services/api_service.dart';
import '../services/local_storage.dart';

/// What getOrders() gives back: the orders, and whether we are offline.
class OrdersResult {
  final List<JuiceOrder> orders;
  final bool offline;
  const OrdersResult(this.orders, this.offline);
}

/// CRUD for orders, with offline support.
//
/// ONLINE: orders go straight to Firebase.
/// OFFLINE :new orders are kept in a "pending" list on the phone
///          and uploaded (synced) when the internet comes back.
class OrderRepository {
  final ApiService api;
  final LocalStorage storage;
  final String userId;
  OrderRepository(this.api, this.storage, this.userId);

  // Each user has their own orders: /orders/{userId}
  String get firebasePath => 'orders/$userId';
  String get savedOrdersKey => '${StorageKeys.ordersCache}_$userId';
  String get pendingKey => '${StorageKeys.pendingOrders}_$userId';

  // ---------- READ ----------

  Future<OrdersResult> getOrders() async {
    try {
      await syncPendingOrders(); // first upload orders made offline
      final data = await api.get(firebasePath); // GET
      await storage.saveJson(savedOrdersKey, data ?? {});

      final List<JuiceOrder> all = [];
      all.addAll(getPendingOrders());
      all.addAll(_toOrderList(data));
      return OrdersResult(all, false);
    } on AppException catch (e) {
      if (!e.isNetworkError) rethrow;

      // Offline: show the saved orders + the orders waiting to sync.
      final List<JuiceOrder> all = [];
      all.addAll(getPendingOrders());
      all.addAll(_toOrderList(storage.readJson(savedOrdersKey)));
      return OrdersResult(all, true);
    }
  }

  // ---------- CREATE ----------

  /// Returns true if saved in Firebase, false if saved offline.
  Future<bool> createOrder(JuiceOrder order) async {
    try {
      await api.post(firebasePath, order.toJson()); // POST
      return true;
    } on AppException catch (e) {
      if (!e.isNetworkError) rethrow;

      // No internet: give it a temporary id and keep it on the phone.
      final time = DateTime.now().millisecondsSinceEpoch;
      final offlineOrder = order.copyWith(id: 'local_$time');
      final pending = getPendingOrders();
      pending.insert(0, offlineOrder);
      await _savePendingOrders(pending);
      return false;
    }
  }

  // ---------- UPDATE ----------

  Future<void> updateOrder(JuiceOrder order) async {
    if (order.isPendingSync) {
      // Not in Firebase yet, so only change the copy on the phone.
      final pending = getPendingOrders();
      for (int i = 0; i < pending.length; i++) {
        if (pending[i].id == order.id) pending[i] = order;
      }
      await _savePendingOrders(pending);
      return;
    }
    await _checkStillPending(order.id);
    await api.put('$firebasePath/${order.id}', order.toJson()); // PUT
  }

  // ---------- DELETE ----------

  Future<void> deleteOrder(JuiceOrder order) async {
    if (order.isPendingSync) {
      await _removePendingOrder(order.id);
      return;
    }
    await _checkStillPending(order.id);
    await api.delete('$firebasePath/${order.id}'); // DELETE
  }

  // ---------- SYNC ----------

  /// Uploads every offline order. Returns how many were uploaded.
  Future<int> syncPendingOrders() async {
    final pending = getPendingOrders();
    int uploaded = 0;
    // Oldest first, so the order of the orders stays the same.
    for (final order in pending.reversed) {
      // If we are still offline, this line throws and the loop stops.
      await api.post(firebasePath, order.toJson());
      await _removePendingOrder(order.id);
      uploaded++;
    }
    return uploaded;
  }

  // ---------- helpers ----------


  Future<void> _checkStillPending(String orderId) async {
    final current = await api.get('$firebasePath/$orderId');
    if (current == null) {
      throw const AppException('This order no longer exists');
    }
    final status = current['status'];
    if (status != 'Pending') {
      throw AppException('Sorry, this order is already "$status"');
    }
  }

  /// Orders made offline that are not in Firebase yet..
  List<JuiceOrder> getPendingOrders() {
    final List<JuiceOrder> orders = [];
    final data = storage.readJson(pendingKey);
    if (data is! List) return orders;

    for (final item in data) {
      final json = Map<String, dynamic>.from(item);
      orders.add(JuiceOrder.fromJson(json['id'], json));
    }
    return orders;
  }

  Future<void> _savePendingOrders(List<JuiceOrder> orders) async {
    final List<Map<String, dynamic>> list = [];
    for (final order in orders) {
      final json = order.toJson();
      json['id'] = order.id; // keep the temporary id
      list.add(json);
    }
    await storage.saveJson(pendingKey, list);
  }

  Future<void> _removePendingOrder(String id) async {
    final pending = getPendingOrders();
    pending.removeWhere((order) => order.id == id);
    await _savePendingOrders(pending);
  }

  /// Firebase gives { "-Nabc": {...}, ... }. We make a list of JuiceOrder objects.
  List<JuiceOrder> _toOrderList(dynamic data) {
    final List<JuiceOrder> orders = [];
    if (data is! Map) return orders;

    for (final id in data.keys) {
      final json = Map<String, dynamic>.from(data[id]);
      orders.add(JuiceOrder.fromJson(id, json));
    }
    // Newest first.
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }
}
