import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/breakpoints.dart';
import '../core/formatters.dart';
import '../models/pedido.dart';
import '../providers/auth_provider.dart';
import '../services/marketplace_service.dart';
import '../widgets/app_shell.dart';
import '../widgets/pedido_card.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  List<PedidoModel> _pedidos = [];
  bool _loading = true;
  String _filtroStatus = 'PENDENTE';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final result = await ref.read(marketplaceServiceProvider).listPedidosAdmin(
            status: _filtroStatus == 'TODOS' ? null : _filtroStatus,
          );
      setState(() => _pedidos = result.items);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _aprovar(int id) async {
    try {
      await ref.read(marketplaceServiceProvider).aprovarPedido(id);
      _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pedido aprovado')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('ApiException: ', ''))),
        );
      }
    }
  }

  Future<void> _rejeitar(int id) async {
    try {
      await ref.read(marketplaceServiceProvider).rejeitarPedido(id);
      _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pedido rejeitado')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('ApiException: ', ''))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = AppBreakpoints.isWide(context);

    return AppShell(
      currentPath: '/admin',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Painel Administrativo'),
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
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'PENDENTE', label: Text('Pendentes')),
                  ButtonSegment(value: 'APROVADO', label: Text('Aprovados')),
                  ButtonSegment(value: 'REJEITADO', label: Text('Rejeitados')),
                  ButtonSegment(value: 'TODOS', label: Text('Todos')),
                ],
                selected: {_filtroStatus},
                onSelectionChanged: (s) {
                  setState(() => _filtroStatus = s.first);
                  _load();
                },
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _pedidos.isEmpty
                      ? const Center(child: Text('Nenhum pedido encontrado'))
                      : isWide
                          ? _buildTable()
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _pedidos.length,
                              itemBuilder: (_, i) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: PedidoCard(
                                  pedido: _pedidos[i],
                                  showActions: true,
                                  onAprovar: () => _aprovar(_pedidos[i].id),
                                  onRejeitar: () => _rejeitar(_pedidos[i].id),
                                ),
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTable() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: DataTable(
        columns: const [
          DataColumn(label: Text('ID')),
          DataColumn(label: Text('Data')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Total')),
          DataColumn(label: Text('Ações')),
        ],
        rows: _pedidos.map((p) {
          return DataRow(cells: [
            DataCell(Text('#${p.id}')),
            DataCell(Text(formatDate(p.createdAt))),
            DataCell(
              Chip(
                label: Text(statusLabel(p.status)),
                backgroundColor: statusColor(p.status).withValues(alpha: 0.15),
              ),
            ),
            DataCell(Text(formatCurrency(p.valorTotal))),
            DataCell(
              p.status == 'PENDENTE'
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.check, color: Colors.green),
                          onPressed: () => _aprovar(p.id),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () => _rejeitar(p.id),
                        ),
                      ],
                    )
                  : const Text('-'),
            ),
          ]);
        }).toList(),
      ),
    );
  }
}
