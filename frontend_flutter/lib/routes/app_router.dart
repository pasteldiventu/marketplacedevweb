import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/admin_screen.dart';
import '../screens/carrinho_screen.dart';
import '../screens/catalogo_screen.dart';
import '../screens/fornecedor_screen.dart';
import '../screens/item_detail_screen.dart';
import '../screens/login_screen.dart';
import '../screens/meus_pedidos_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = authState.isAuthenticated;
      final isLogin = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLogin) return '/login';
      if (isLoggedIn && isLogin) {
        final role = authState.user!.role;
        switch (role) {
          case 'ADMIN':
            return '/admin';
          case 'SUPPLIER':
            return '/fornecedor';
          default:
            return '/catalogo';
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/catalogo',
        builder: (_, __) => const CatalogoScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, state) => ItemDetailScreen(
              itemId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/carrinho',
        builder: (_, __) => const CarrinhoScreen(),
      ),
      GoRoute(
        path: '/pedidos',
        builder: (_, __) => const MeusPedidosScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (_, __) => const AdminScreen(),
      ),
      GoRoute(
        path: '/fornecedor',
        builder: (_, __) => const FornecedorScreen(),
        routes: [
          GoRoute(
            path: 'pedidos',
            builder: (_, __) => const FornecedorScreen(),
          ),
        ],
      ),
    ],
  );
});
