import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../data/models/juice.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favourites_provider.dart';
import '../../providers/menu_provider.dart';
import '../../providers/theme_provider.dart';
import '../widgets/juice_card.dart';
import 'juice_details_screen.dart';
import 'login_screen.dart';

/// TAB 4 - Profile: user details, Dark mode, Favourites, Logout.
class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await ref.read(authProvider.notifier).logout();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final isDark = ref.watch(darkModeProvider);
    final favouriteIds = ref.watch(favouritesProvider);
    final menu = ref.watch(menuProvider);

    // Find the juices whose id is in the favourites list.
    final List<Juice> favourites = [];
    final menuResult = menu.value;
    if (menuResult != null) {
      for (final juice in menuResult.juices) {
        if (favouriteIds.contains(juice.id)) favourites.add(juice);
      }
    }

    // First letter of the name for the round avatar.
    String letter = '?';
    if (user != null && user.name.isNotEmpty) {
      letter = user.name[0].toUpperCase();
    }

    // One card for each favourite juice.
    final List<Widget> favouriteCards = [];
    for (final juice in favourites) {
      favouriteCards.add(JuiceCard(
        juice: juice,
        isFavourite: true,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => JuiceDetailsScreen(juice: juice))),
        onFavouriteTap: () =>
            ref.read(favouritesProvider.notifier).toggle(juice.id),
      ));
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        CircleAvatar(
          radius: 40,
          child: Text(letter, style: const TextStyle(fontSize: 32)),
        ),
        const SizedBox(height: 8),
        Text(user?.name ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text(user?.email ?? '', textAlign: TextAlign.center),
        const SizedBox(height: 16),

        // ⭐ Special feature 2: Dark mode
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: SwitchListTile(
            key: const Key('dark_mode_switch'),
            secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
            title: const Text('Dark mode'),
            value: isDark,
            onChanged: (value) =>
                ref.read(darkModeProvider.notifier).setDarkMode(value),
          ),
        ),
        const SizedBox(height: 16),

        // ⭐ Special feature 1: Favourites
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text('❤️ My favourite juices',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        if (favourites.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('No favourites yet. Tap the ♡ on any juice.'),
          )
        else
          Column(children: favouriteCards),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OutlinedButton.icon(
            key: const Key('logout_button'),
            onPressed: () => _logout(context, ref),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ),
        const SizedBox(height: 16),
        const Text('${AppConstants.appName} v1.0 • by ${AppConstants.author}',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
      ],
    );
  }
}
