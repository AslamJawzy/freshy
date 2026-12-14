import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/juice.dart';
import '../../data/models/juice_order.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favourites_provider.dart';
import '../../providers/menu_provider.dart';
import '../../providers/orders_provider.dart';
import '../widgets/juice_avatar.dart';
import '../widgets/offline_banner.dart';
import 'juice_details_screen.dart';

class HomeTab extends ConsumerWidget {
  final ValueChanged<int> onOpenTab;
  const HomeTab({super.key, required this.onOpenTab});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final menu = ref.watch(menuProvider);
    final orders = ref.watch(ordersProvider);
    final favourites = ref.watch(favouritesProvider);

    // .value is null while loading or when there is an error.
    final menuResult = menu.value;
    final ordersResult = orders.value;

    List<Juice> juices = [];
    if (menuResult != null) juices = menuResult.juices;

    List<JuiceOrder> orderList = [];
    if (ordersResult != null) orderList = ordersResult.orders;

    // Count the orders that are waiting to be sent to Firebase.
    int pending = 0;
    for (final order in orderList) {
      if (order.isPendingSync) pending++;
    }

    bool offline = false;
    if (menuResult != null && menuResult.fromCache) offline = true;
    if (ordersResult != null && ordersResult.offline) offline = true;


    Juice? special;
    if (juices.isNotEmpty) {
      special = juices[DateTime.now().day % juices.length];
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(menuProvider.notifier).refresh();
        await ref.read(ordersProvider.notifier).reload();
      },
      child: ListView(
        children: [
          if (offline)
            const OfflineBanner(
                message: 'You are offline. Showing saved data.'),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hi, ${user?.name ?? 'Juice lover'} 👋',
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold)),
                const Text('What would you like to drink today?'),
                const SizedBox(height: 16),
                if (menuResult == null && menu.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (special != null)
                  _SpecialCard(juice: special),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _StatBox(
                        icon: Icons.receipt_long,
                        label: 'My orders',
                        value: '${orderList.length}',
                        onTap: () => onOpenTab(2)),
                    _StatBox(
                        icon: Icons.cloud_upload_outlined,
                        label: 'To sync',
                        value: '$pending',
                        onTap: () => onOpenTab(2)),
                    _StatBox(
                        icon: Icons.favorite,
                        label: 'Favourites',
                        value: '${favourites.length}',
                        onTap: () => onOpenTab(3)),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => onOpenTab(1),
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50)),
                  icon: const Icon(Icons.local_drink),
                  label: const Text('See the full menu'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecialCard extends StatelessWidget {
  final Juice juice;
  const _SpecialCard({required this.juice});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => JuiceDetailsScreen(juice: juice))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              JuiceAvatar(
                  emoji: juice.emoji, category: juice.category, size: 72),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('⭐ JUICE OF THE DAY',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                    Text(juice.name,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('Rs. ${juice.price.toStringAsFixed(0)}'),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  const _StatBox(
      {required this.icon,
      required this.label,
      required this.value,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 4),
                Text(value,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                Text(label, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
