import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/juice_order.dart';
import '../data/repositories/order_repository.dart';
import 'auth_provider.dart';
import 'core_providers.dart';


final orderRepositoryProvider = Provider<OrderRepository?>((ref) {
  final user = ref.watch(authProvider);
  if (user == null) return null;
  return OrderRepository(
      ref.watch(apiServiceProvider), ref.watch(localStorageProvider), user.id);
});


class OrdersNotifier extends AsyncNotifier<OrdersResult> {
  @override
  Future<OrdersResult> build() async {
    final repo = ref.watch(orderRepositoryProvider);
    if (repo == null) return const OrdersResult([], false);
    return repo.getOrders();
  }

  /// Reads the orders again and updates the screen.
  Future<void> reload() async {
    final repo = ref.read(orderRepositoryProvider);
    if (repo == null) return;
    try {
      state = AsyncData(await repo.getOrders());
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  /// Returns true = sent to Firebase, false = saved offline.
  Future<bool> addOrder(JuiceOrder order) async {
    final repo = ref.read(orderRepositoryProvider)!;
    final online = await repo.createOrder(order);
    await reload();
    return online;
  }

  Future<void> updateOrder(JuiceOrder order) async {
    final repo = ref.read(orderRepositoryProvider)!;
    await repo.updateOrder(order);
    await reload();
  }

  Future<void> deleteOrder(JuiceOrder order) async {
    final repo = ref.read(orderRepositoryProvider)!;
    await repo.deleteOrder(order);
    await reload();
  }

  /// Uploads offline orders. Returns how many were uploaded.
  Future<int> syncNow() async {
    final repo = ref.read(orderRepositoryProvider)!;
    final count = await repo.syncPendingOrders();
    await reload();
    return count;
  }
}

final ordersProvider =
    AsyncNotifierProvider<OrdersNotifier, OrdersResult>(OrdersNotifier.new);
