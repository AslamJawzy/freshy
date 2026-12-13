import 'package:flutter/material.dart';

import '../../data/models/juice.dart';
import 'juice_avatar.dart';

/// CUSTOM COMPONENT: one juice in a list (used in Menu, Home and Profile).
class JuiceCard extends StatelessWidget {
  final Juice juice;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onFavouriteTap;

  const JuiceCard({
    super.key,
    required this.juice,
    required this.isFavourite,
    required this.onTap,
    required this.onFavouriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        onTap: onTap,
        leading: JuiceAvatar(emoji: juice.emoji, category: juice.category),
        title: Text(juice.name,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          juice.available
              ? '${juice.category} • Rs. ${juice.price.toStringAsFixed(0)}'
              : '${juice.category} • Not available today',
        ),
        trailing: IconButton(
          tooltip: isFavourite ? 'Remove favourite' : 'Add to favourites',
          onPressed: onFavouriteTap,
          icon: Icon(
            isFavourite ? Icons.favorite : Icons.favorite_border,
            color: Colors.red,
          ),
        ),
      ),
    );
  }
}
