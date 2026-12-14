import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/juice_order.dart';
import '../../providers/orders_provider.dart';
import '../widgets/offline_banner.dart';
import '../widgets/status_badge.dart';
import '../widgets/ui_helpers.dart';
import 'order_form_screen.dart';

/// TAB 3 - My Orders: READ list, UPDATE (tap), DELETE (cancel), SYNC.
class OrdersTab extends ConsumerWidget {
  const OrdersTab({super.key});

  Future<void> _cancel(
      BuildContext context, WidgetRef ref, JuiceOrder order) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel order?'),
        content: Text('Do you want to cancel your ${order.juiceName}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Yes, cancel')),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await ref.read(ordersProvider.notifier).deleteOrder(order);
      if (context.mounted) showMessage(context, 'Order cancelled');
    } catch (e) {
      if (context.mounted) showMessage(context, e.toString(), isError: true);
    }
  }

  Future<void> _sync(BuildContext context, WidgetRef ref) async {
    try {
      final count = await ref.read(ordersProvider.notifier).syncNow();
      if (context.mounted) showMessage(context, '$count order(s) sent ✅');
    } catch (e) {
      if (context.mounted) showMessage(context, e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);

    return orders.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.read(ordersProvider.notifier).reload()),
      data: (result) {
        // Count the orders made offline (waiting to sync).
        int pending = 0;
        for (final order in result.orders) {
          if (order.isPendingSync) pending++;
        }
        return Column(
          children: [
            if (result.offline)
              const OfflineBanner(
                  message: 'Offline: showing saved orders. '
                      'New orders will be sent later.'),
            if (pending > 0)
              Card(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: ListTile(
                  leading: const Icon(Icons.cloud_upload_outlined),
                  title: Text('$pending order(s) waiting to sync'),
                  trailing: FilledButton(
                      onPressed: () => _sync(context, ref),
                      child: const Text('Sync now')),
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.read(ordersProvider.notifier).reload(),
                child: result.orders.isEmpty
                    ? ListView(children: const [
                        SizedBox(height: 100),
                        Center(
                            child: Text('🥤', style: TextStyle(fontSize: 56))),
                        Center(
                            child: Text('No orders yet. Order from the Menu!')),
                      ])
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: result.orders.length,
                        itemBuilder: (context, index) {
                          final order = result.orders[index];
                          return _OrderTile(
                            order: order,
                            onEdit: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        OrderFormScreen(existingOrder: order))),
                            onCancel: () => _cancel(context, ref, order),
                          );
                        },
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OrderTile extends StatelessWidget {
  final JuiceOrder order;
  final VoidCallback onEdit;
  final VoidCallback onCancel;
  const _OrderTile(
      {required this.order, required this.onEdit, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(order.emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${order.quantity} x ${order.juiceName}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('${order.size} • ${order.sugar}'
                          '${order.withIce ? ' • Ice' : ''}'),
                    ],
                  ),
                ),
                StatusBadge(
                    status: order.status, waitingToSync: order.isPendingSync),
              ],
            ),
            if (order.note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('Note: ${order.note}',
                    style: const TextStyle(fontStyle: FontStyle.italic)),
              ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total: Rs. ${order.total.toStringAsFixed(0)}',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const Text('💵 ${JuiceOrder.payment}',
                          style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                if (order.canChange) ...[
                  IconButton(
                      tooltip: 'Edit order',
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit)),
                  IconButton(
                      tooltip: 'Cancel order',
                      onPressed: onCancel,
                      color: Colors.red,
                      icon: const Icon(Icons.delete_outline)),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
