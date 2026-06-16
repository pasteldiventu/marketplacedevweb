import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/breakpoints.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';

class AppShell extends ConsumerWidget {
  final Widget child;
  final String currentPath;

  const AppShell({super.key, required this.child, required this.currentPath});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user!;
    final isWide = AppBreakpoints.isWide(context);
    final cartCount = ref.watch(cartProvider).length;

    final destinations = _destinationsForRole(user.role, cartCount);

    if (isWide) {
      final isExtended = MediaQuery.sizeOf(context).width >= 900;

      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: isExtended,
              selectedIndex: _selectedIndex(destinations, currentPath),
              onDestinationSelected: (i) => context.go(destinations[i].path),
              // extended=true não pode usar labelType.all (assertion do Flutter)
              labelType: isExtended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              destinations: destinations
                  .map((d) => NavigationRailDestination(
                        icon: d.icon,
                        selectedIcon: d.selectedIcon,
                        label: Text(d.label),
                      ))
                  .toList(),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex(destinations, currentPath),
        onDestinationSelected: (i) => context.go(destinations[i].path),
        destinations: destinations
            .map((d) => NavigationDestination(
                  icon: d.icon,
                  selectedIcon: d.selectedIcon,
                  label: d.label,
                ))
            .toList(),
      ),
    );
  }

  int _selectedIndex(List<_NavItem> items, String path) {
    // Caminhos mais específicos primeiro (ex: /fornecedor/pedidos antes de /fornecedor)
    final sorted = [...items]..sort((a, b) => b.path.length.compareTo(a.path.length));
    for (final item in sorted) {
      if (path.startsWith(item.path)) {
        return items.indexOf(item);
      }
    }
    return 0;
  }

  List<_NavItem> _destinationsForRole(String role, int cartCount) {
    switch (role) {
      case 'ADMIN':
        return [
          _NavItem('/admin', 'Pedidos',
              const Icon(Icons.admin_panel_settings_outlined),
              const Icon(Icons.admin_panel_settings)),
        ];
      case 'SUPPLIER':
        return [
          _NavItem('/fornecedor', 'Meus Itens',
              const Icon(Icons.inventory_2_outlined),
              const Icon(Icons.inventory_2)),
          _NavItem('/fornecedor/pedidos', 'Pedidos',
              const Icon(Icons.receipt_long_outlined),
              const Icon(Icons.receipt_long)),
        ];
      default:
        return [
          _NavItem('/catalogo', 'Catálogo',
              const Icon(Icons.storefront_outlined), const Icon(Icons.storefront)),
          _NavItem(
            '/carrinho',
            'Carrinho',
            Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart),
            ),
          ),
          _NavItem('/pedidos', 'Meus Pedidos',
              const Icon(Icons.list_alt_outlined), const Icon(Icons.list_alt)),
        ];
    }
  }
}

class _NavItem {
  final String path;
  final String label;
  final Widget icon;
  final Widget selectedIcon;

  _NavItem(this.path, this.label, this.icon, this.selectedIcon);
}
