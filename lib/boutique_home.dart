import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'cart_page.dart';
import 'catalog_page.dart';
import 'profile_page.dart';

class BoutiqueHome extends StatefulWidget {
  const BoutiqueHome({super.key, required this.user});

  final User user;

  @override
  State<BoutiqueHome> createState() => _BoutiqueHomeState();
}

class _BoutiqueHomeState extends State<BoutiqueHome> {
  int _selectedIndex = 0;
  final _openedTabs = {0};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          const CatalogPage(),
          if (_openedTabs.contains(1)) const CartPage() else const SizedBox(),
          if (_openedTabs.contains(2))
            ProfilePage(user: widget.user)
          else
            const SizedBox(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
            _openedTabs.add(index);
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.checkroom_outlined),
            selectedIcon: Icon(Icons.checkroom),
            label: 'Acheter',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Panier',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
