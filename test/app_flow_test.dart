import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freshy/data/services/api_service.dart';
import 'package:freshy/main.dart';
import 'package:freshy/providers/core_providers.dart';
import 'package:freshy/ui/screens/order_form_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_firebase.dart';

void main() {
  testWidgets('Login -> order a juice -> edit -> favourite -> dark mode',
      (tester) async {
    // Phone-sized screen (like a Pixel).
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final server = FakeFirebase();

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        apiServiceProvider.overrideWithValue(
            ApiService(server.client, databaseUrl: FakeFirebase.url)),
      ],
      child: const FreshyApp(),
    ));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Login validation
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pump();
    expect(find.text('Please enter your email'), findsOneWidget);

    // Wrong password -> friendly error
    await tester.enterText(
        find.byKey(const Key('login_email')), 'aslam@gmail.com');
    await tester.enterText(
        find.byKey(const Key('login_password')), 'wrongpass');
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();
    expect(find.text('Wrong email or password'), findsOneWidget);

    // Correct login
    await tester.enterText(
        find.byKey(const Key('login_password')), 'secret123');
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();
    expect(find.text('Hi, aslam 👋'), findsOneWidget);

    // Menu tab + search
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('menu_search')), 'banana');
    await tester.pumpAndSettle();
    expect(find.text('Banana Shake'), findsOneWidget);
    expect(find.text('Green Detox'), findsNothing);

    // Favourite it
    await tester.tap(find.byTooltip('Add to favourites'));
    await tester.pump();
    expect(prefs.getStringList('favourites'), ['j3']);

    // Details -> order form
    await tester.tap(find.text('Banana Shake'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('order_this_juice')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Large'));
    await tester.tap(find.byKey(const Key('qty_plus')));
    await tester.pump();
    expect(find.text('Rs. 1600'), findsOneWidget); // 500 x 1.6 x 2
    expect(find.text('Payment: Cash on pickup'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('save_order')), 200,
        scrollable: find
            .descendant(
                of: find.byType(OrderFormScreen),
                matching: find.byType(Scrollable))
            .first);
    await tester.ensureVisible(find.byKey(const Key('save_order')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save_order')));
    await tester.pumpAndSettle();
    expect(server.db['orders']['user1'].length, 1);

    // Wait for the "Order placed" message to go away.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Back to tabs -> My Orders
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    expect(find.text('2 x Banana Shake'), findsOneWidget);
    expect(find.text('Total: Rs. 1600'), findsOneWidget);
    expect(find.text('💵 Cash on pickup'), findsOneWidget);

    // Edit the order
    await tester.tap(find.byTooltip('Edit order'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('qty_minus')));
    await tester.pump();
    await tester.scrollUntilVisible(find.byKey(const Key('save_order')), 200,
        scrollable: find
            .descendant(
                of: find.byType(OrderFormScreen),
                matching: find.byType(Scrollable))
            .first);
    await tester.ensureVisible(find.byKey(const Key('save_order')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save_order')));
    await tester.pumpAndSettle();
    expect(find.text('1 x Banana Shake'), findsOneWidget);

    // Cancel (delete) the order
    await tester.tap(find.byTooltip('Cancel order'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, cancel'));
    await tester.pumpAndSettle();
    expect(find.text('No orders yet. Order from the Menu!'), findsOneWidget);

    // Profile: favourite shows, dark mode works
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Banana Shake'), findsWidgets);
    await tester.tap(find.byKey(const Key('dark_mode_switch')));
    await tester.pumpAndSettle();
    expect(prefs.getBool('dark_mode'), true);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);

    // Close the app before the test screen size is reset.
    await tester.pumpWidget(const SizedBox());
  });
}
