import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/user_data_provider.dart';

// Bottom navigation for Home (0) and Favorites (1).
// The badge shows the current user's favorite count.
class AppBottomNavBar extends ConsumerWidget {
  final int currentIndex;

  const AppBottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteCount = ref.watch(currentUserDataProvider).favoriteIds.length;

    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) {
        if (index == currentIndex) return;
        context.go(index == 0 ? '/home' : '/favorites');
      },
      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Badge(
            isLabelVisible: favoriteCount > 0,
            label: Text('$favoriteCount'),
            child: const Icon(Icons.favorite_border),
          ),
          selectedIcon: Badge(
            isLabelVisible: favoriteCount > 0,
            label: Text('$favoriteCount'),
            child: const Icon(Icons.favorite),
          ),
          label: 'Favorites',
        ),
      ],
    );
  }
}
