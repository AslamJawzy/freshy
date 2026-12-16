import 'package:flutter_test/flutter_test.dart';
import 'package:freshy/data/models/juice.dart';
import 'package:freshy/data/models/juice_order.dart';
import 'package:freshy/data/repositories/menu_repository.dart';
import 'package:freshy/data/repositories/order_repository.dart';
import 'package:freshy/data/services/api_service.dart';
import 'package:freshy/data/services/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_firebase.dart';

JuiceOrder newOrder() => JuiceOrder(
      id: '',
      juiceId: 'j1',
      juiceName: 'Orange Sunrise',
      emoji: '🍊',
      unitPrice: 450,
      size: 'Small',
      sugar: 'Normal',
      withIce: true,
      quantity: 1,
      note: '',
      status: 'Pending',
      createdAt: DateTime.now().toIso8601String(),
    );

void main() {
  late FakeFirebase server;
  late LocalStorage storage;
  late ApiService api;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = LocalStorage(await SharedPreferences.getInstance());
    server = FakeFirebase();
    api = ApiService(server.client, databaseUrl: FakeFirebase.url);
  });

  test('Menu: online loads from Firebase, offline uses saved copy', () async {
    final repo = MenuRepository(api, storage);
    final online = await repo.getMenu();
    expect(online.fromCache, false);
    expect(online.juices.length, 3);

    server.online = false;
    final offline = await repo.getMenu();
    expect(offline.fromCache, true);
    expect(offline.juices.length, 3);
  });

  test('Menu: add a new juice (POST) shows in the menu', () async {
    final repo = MenuRepository(api, storage);
    await repo.addJuice(const Juice(
      id: '',
      name: 'Mango Magic',
      emoji: '🥭',
      category: 'Fruit',
      price: 550,
      description: 'Fresh mango',
      available: true,
    ));
    final result = await repo.getMenu();
    expect(result.juices.length, 4);
    expect(result.juices.any((j) => j.name == 'Mango Magic'), true);
  });

  test('Orders: full CRUD online', () async {
    final repo = OrderRepository(api, storage, 'user1');
    expect(await repo.createOrder(newOrder()), true); // CREATE
    var result = await repo.getOrders(); // READ
    expect(result.orders.length, 1);

    final order = result.orders.first;
    await repo.updateOrder(order.copyWith(quantity: 3)); // UPDATE
    result = await repo.getOrders();
    expect(result.orders.first.quantity, 3);

    await repo.deleteOrder(result.orders.first); // DELETE
    result = await repo.getOrders();
    expect(result.orders, isEmpty);
  });

  test('Orders: made offline are synced when back online', () async {
    final repo = OrderRepository(api, storage, 'user1');
    server.online = false;
    expect(await repo.createOrder(newOrder()), false); // saved offline
    final offline = await repo.getOrders();
    expect(offline.offline, true);
    expect(offline.orders.single.isPendingSync, true);

    server.online = true;
    final online = await repo.getOrders(); // syncs first
    expect(online.orders.single.isPendingSync, false);
    expect(repo.getPendingOrders().length, 0);
  });

  test('Conflict: cannot edit an order the bar is already preparing', () async {
    final repo = OrderRepository(api, storage, 'user1');
    await repo.createOrder(newOrder());
    final order = (await repo.getOrders()).orders.first;

    // The juice bar changes the status on the server.
    server.db['orders']['user1'][order.id]['status'] = 'Preparing';

    expect(() => repo.updateOrder(order.copyWith(quantity: 5)),
        throwsA(isA<Exception>()));
  });
}
