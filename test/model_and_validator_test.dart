import 'package:freshy/data/models/app_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshy/core/validators.dart';
import 'package:freshy/data/models/juice.dart';
import 'package:freshy/data/models/juice_order.dart';

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('aslam@'), isNotNull);
      expect(Validators.email('aslam@gmail.com'), isNull);
    });
    test('password needs 6 characters', () {
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });
    test('name needs 3 letters', () {
      expect(Validators.name('A'), isNotNull);
      expect(Validators.name('Aslam'), isNull);
    });
  });

  group('Models (JSON to Dart)', () {
    test('Juice.fromJson reads Firebase data', () {
      final juice = Juice.fromJson('j1', {
        'name': 'Mango Magic',
        'emoji': '🥭',
        'category': 'Fruit',
        'price': 550,
        'description': 'Sweet',
        'available': true,
      });
      expect(juice.id, 'j1');
      expect(juice.price, 550.0);
    });

    test('Order total = price x size x quantity', () {
      const order = JuiceOrder(
        id: '',
        juiceId: 'j1',
        juiceName: 'Orange',
        emoji: '🍊',
        unitPrice: 500,
        size: 'Large',
        sugar: 'Less',
        withIce: true,
        quantity: 2,
        note: '',
        status: 'Pending',
        createdAt: '2026-12-08',
      );
      expect(order.total, 1600); // 500 x 1.6 x 2
      expect(order.priceBreakdown, 'Rs. 500 x 1.6 (Large) x 2');
      expect(order.toJson()['payment'], 'Cash on pickup');
      final again = JuiceOrder.fromJson('x', order.toJson());
      expect(again.size, 'Large');
      expect(again.quantity, 2);
    });
  });

  test('Only admin@freshy.com is admin', () {
    const admin = AppUser(id: '1', name: 'Owner', email: 'admin@freshy.com');
    const customer = AppUser(id: '2', name: 'Aslam', email: 'aslam@gmail.com');
    expect(admin.isAdmin, true);
    expect(customer.isAdmin, false);
  });
}
