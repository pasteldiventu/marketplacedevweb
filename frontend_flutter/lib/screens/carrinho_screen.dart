import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/formatters.dart';
import '../providers/cart_provider.dart';
import '../services/marketplace_service.dart';
import '../widgets/app_shell.dart';

class CarrinhoScreen extends ConsumerStatefulWidget {
  const CarrinhoScreen({super.key});

  @override
  ConsumerState<CarrinhoScreen> createState() => _CarrinhoScreenState();
}

class _CarrinhoScreenState extends ConsumerState<CarrinhoScreen> {
  bool _submitting = false;

  Future<void> _finalizarPedido() async {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) return;

    setState(() => _submitting = true);
    try {
      await ref.read(marketplaceServiceProvider).criarPedido(
            cart
                .map((c) => {
                      'item_ata_id': c.itemAtaId,
                      'quantidade': c.quantidade,
                    })
                .toList(),
          );
      ref.read(cartProvider.notifier).clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pedido criado com sucesso!')),
        );
        context.go('/pedidos');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('ApiException: ', '')),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final total = ref.read(cartProvider.notifier).total;

    return AppShell(
      currentPath: '/carrinho',
      child: Scaffold(
        appBar: AppBar(title: const Text('Carrinho')),
        body: cart.isEmpty
            ? const Center(child: Text('Carrinho vazio'))
            : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: cart.length,
                      itemBuilder: (_, i) {
                        final item = cart[i];
                        return Card(
                          child: ListTile(
                            title: Text(item.descricao,
                                maxLines: 2, overflow: TextOverflow.ellipsis),
                            subtitle: Text(
                              '${item.fornecedor}\n${formatCurrency(item.valorUnitario)} / un',
                            ),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove),
                                  onPressed: () {
                                    if (item.quantidade > 1) {
                                      ref
                                          .read(cartProvider.notifier)
                                          .updateQuantity(
                                            item.itemAtaId,
                                            item.quantidade - 1,
                                          );
                                    }
                                  },
                                ),
                                Text(item.quantidade.toStringAsFixed(0)),
                                IconButton(
                                  icon: const Icon(Icons.add),
                                  onPressed: () {
                                    if (item.quantidade < item.saldoDisponivel) {
                                      ref
                                          .read(cartProvider.notifier)
                                          .updateQuantity(
                                            item.itemAtaId,
                                            item.quantidade + 1,
                                          );
                                    }
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => ref
                                      .read(cartProvider.notifier)
                                      .removeItem(item.itemAtaId),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      border: Border(
                        top: BorderSide(color: Theme.of(context).dividerColor),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total',
                                style: Theme.of(context).textTheme.titleLarge),
                            Text(
                              formatCurrency(total),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _submitting ? null : _finalizarPedido,
                            child: _submitting
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child:
                                        CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('Finalizar Pedido'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
