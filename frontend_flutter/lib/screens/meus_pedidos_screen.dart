import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/pedido.dart';
import '../providers/auth_provider.dart';
import '../services/marketplace_service.dart';
import '../widgets/app_shell.dart';
import '../widgets/pedido_card.dart';
import 'package:go_router/go_router.dart';

class MeusPedidosScreen extends ConsumerStatefulWidget {
  const MeusPedidosScreen({super.key});

  @override
  ConsumerState<MeusPedidosScreen> createState() => _MeusPedidosScreenState();
}

class _MeusPedidosScreenState extends ConsumerState<MeusPedidosScreen> {
  List<PedidoModel> _pedidos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final result =
          await ref.read(marketplaceServiceProvider).meusPedidos();
      setState(() => _pedidos = result.items);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentPath: '/pedidos',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Meus Pedidos'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
            ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _pedidos.isEmpty
                ? const Center(child: Text('Nenhum pedido realizado'))
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _pedidos.length,
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PedidoCard(pedido: _pedidos[i]),
                      ),
                    ),
                  ),
      ),
    );
  }
}
