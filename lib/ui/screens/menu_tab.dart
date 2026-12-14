import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/juice.dart';
import '../../data/repositories/menu_repository.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favourites_provider.dart';
import '../../providers/menu_provider.dart';
import '../widgets/juice_card.dart';
import '../widgets/offline_banner.dart';
import '../widgets/ui_helpers.dart';
import 'add_juice_screen.dart';
import 'juice_details_screen.dart';

/// TAB 2 - Menu list with search and category filter.
class MenuTab extends ConsumerStatefulWidget {
  const MenuTab({super.key});

  @override
  ConsumerState<MenuTab> createState() => _MenuTabState();
}

class _MenuTabState extends ConsumerState<MenuTab> {
  String _search = '';
  String _category = 'All';
  static const _categories = ['All', 'Fruit', 'Detox', 'Smoothie'];

  @override
  Widget build(BuildContext context) {
    final menu = ref.watch(menuProvider);
    final favourites = ref.watch(favouritesProvider);

    // Only the admin (owner) can see the + button to add juices.
    final user = ref.watch(authProvider);
    final isAdmin = user != null && user.isAdmin;

    // Scaffold here only to show the + button over the list.
    return Scaffold(
      floatingActionButton: isAdmin ? _addButton() : null,
      body: _buildBody(menu, favourites),
    );
  }

  /// The + button. Opens the "Add new juice" screen.
  Widget _addButton() {
    return FloatingActionButton(
      key: const Key('add_juice_button'),
      tooltip: 'Add new juice',
      onPressed: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => const AddJuiceScreen())),
      child: const Icon(Icons.add),
    );
  }

  Widget _buildBody(AsyncValue<MenuResult> menu, Set<String> favourites) {
    return menu.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorView(
        message: error.toString(),
        onRetry: () => ref.read(menuProvider.notifier).refresh(),
      ),
      data: (result) {
        // Keep only the juices that match the search text and category.
        final List<Juice> juices = [];
        for (final juice in result.juices) {
          final matchesSearch =
              juice.name.toLowerCase().contains(_search.toLowerCase());
          final matchesCategory =
              _category == 'All' || juice.category == _category;
          if (matchesSearch && matchesCategory) juices.add(juice);
        }

        // One chip for each category.
        final List<Widget> chips = [];
        for (final category in _categories) {
          chips.add(Padding(
            padding: const EdgeInsets.all(4),
            child: ChoiceChip(
              label: Text(category),
              selected: _category == category,
              onSelected: (_) => setState(() => _category = category),
            ),
          ));
        }

        return Column(
          children: [
            if (result.fromCache)
              const OfflineBanner(
                  message: 'Offline: showing the menu saved on your phone.'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                key: const Key('menu_search'),
                decoration: const InputDecoration(
                  hintText: 'Search juices...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (value) => setState(() => _search = value),
              ),
            ),
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: chips,
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.read(menuProvider.notifier).refresh(),
                child: juices.isEmpty
                    ? ListView(children: const [
                        SizedBox(height: 80),
                        Center(child: Text('No juices found 🍹')),
                      ])
                    : ListView.builder(
                        itemCount: juices.length,
                        itemBuilder: (context, index) {
                          final juice = juices[index];
                          return JuiceCard(
                            juice: juice,
                            isFavourite: favourites.contains(juice.id),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        JuiceDetailsScreen(juice: juice))),
                            onFavouriteTap: () => ref
                                .read(favouritesProvider.notifier)
                                .toggle(juice.id),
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
