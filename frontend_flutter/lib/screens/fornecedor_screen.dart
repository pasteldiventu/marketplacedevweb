import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/breakpoints.dart';
import '../core/formatters.dart';
import '../models/item_ata.dart';
import '../models/pedido.dart';
import '../providers/auth_provider.dart';
import '../services/marketplace_service.dart';
import '../widgets/app_shell.dart';
import '../widgets/pedido_card.dart';

class FornecedorScreen extends ConsumerStatefulWidget {
  const FornecedorScreen({super.key});

  @override
  ConsumerState<FornecedorScreen> createState() => _FornecedorScreenState();
}

class _FornecedorScreenState extends ConsumerState<FornecedorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<ItemAtaModel> _itens = [];
  List<PedidoModel> _pedidos = [];
  bool _loadingItens = true;
  bool _loadingPedidos = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadItens();
    _loadPedidos();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadItens() async {
    setState(() => _loadingItens = true);
    try {
      final result =
          await ref.read(marketplaceServiceProvider).listMeusItens();
      setState(() => _itens = result.items);
    } finally {
      setState(() => _loadingItens = false);
    }
  }

  Future<void> _loadPedidos() async {
    setState(() => _loadingPedidos = true);
    try {
      final result =
          await ref.read(marketplaceServiceProvider).pedidosFornecedor();
      setState(() => _pedidos = result.items);
    } finally {
      setState(() => _loadingPedidos = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = AppBreakpoints.isWide(context);
    final currentPath = _tabController.index == 0 ? '/fornecedor' : '/fornecedor/pedidos';

    return AppShell(
      currentPath: currentPath,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Painel do Fornecedor'),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Meus Itens', icon: Icon(Icons.inventory_2)),
              Tab(text: 'Pedidos', icon: Icon(Icons.receipt_long)),
            ],
          ),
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
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildItensTab(isWide),
            _buildPedidosTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildItensTab(bool isWide) {
    if (_loadingItens) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_itens.isEmpty) {
      return const Center(child: Text('Nenhum item cadastrado'));
    }

    if (isWide) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Descrição')),
            DataColumn(label: Text('Preço')),
            DataColumn(label: Text('Saldo')),
            DataColumn(label: Text('Consumo')),
          ],
          rows: _itens.map((item) {
            final consumo = item.consumo ??
                (item.quantidadeTotal - item.saldoDisponivel);
            return DataRow(cells: [
              DataCell(Text(item.descricao, maxLines: 2)),
              DataCell(Text(formatCurrency(item.valorUnitario))),
              DataCell(Text(item.saldoDisponivel.toStringAsFixed(0))),
              DataCell(Text(consumo.toStringAsFixed(0))),
            ]);
          }).toList(),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _itens.length,
      itemBuilder: (_, i) {
        final item = _itens[i];
        final consumo =
            item.consumo ?? (item.quantidadeTotal - item.saldoDisponivel);
        return Card(
          child: ListTile(
            title: Text(item.descricao),
            subtitle: Text(formatCurrency(item.valorUnitario)),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Saldo: ${item.saldoDisponivel.toStringAsFixed(0)}'),
                Text('Consumo: ${consumo.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPedidosTab() {
    if (_loadingPedidos) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_pedidos.isEmpty) {
      return const Center(child: Text('Nenhum pedido relacionado'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _pedidos.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: PedidoCard(pedido: _pedidos[i]),
      ),
    );
  }
}
