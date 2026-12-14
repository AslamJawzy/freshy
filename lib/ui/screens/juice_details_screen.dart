import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/juice.dart';
import '../../providers/favourites_provider.dart';
import '../widgets/juice_avatar.dart';
import 'order_form_screen.dart';

/// Shows one juice. The juice is passed in the constructor.
class JuiceDetailsScreen extends ConsumerWidget {
  final Juice juice;
  const JuiceDetailsScreen({super.key, required this.juice});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavourite = ref.watch(favouritesProvider).contains(juice.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(juice.name),
        actions: [
          IconButton(
            tooltip: isFavourite ? 'Remove favourite' : 'Add to favourites',
            onPressed: () =>
                ref.read(favouritesProvider.notifier).toggle(juice.id),
            icon: Icon(isFavourite ? Icons.favorite : Icons.favorite_border,
                color: Colors.red),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: JuiceAvatar(
                emoji: juice.emoji, category: juice.category, size: 140),
          ),
          const SizedBox(height: 24),
          Text(juice.name,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Center(child: Chip(label: Text(juice.category))),
          const SizedBox(height: 16),
          Text(juice.description,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.4)),
          const SizedBox(height: 24),
          Text('Rs. ${juice.price.toStringAsFixed(0)}',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary)),
          const Text('(Small size price)', textAlign: TextAlign.center),
          const SizedBox(height: 32),
          FilledButton.icon(
            key: const Key('order_this_juice'),
            onPressed: juice.available
                ? () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => OrderFormScreen(juice: juice)))
                : null,
            style:
                FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            icon: const Icon(Icons.shopping_cart_checkout),
            label: Text(juice.available ? 'Order this juice' : 'Not available'),
          ),
        ],
      ),
    );
  }
}
