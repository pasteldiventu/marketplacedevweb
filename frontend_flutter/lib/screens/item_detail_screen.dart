import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/formatters.dart';
import '../models/item_ata.dart';
import '../providers/cart_provider.dart';
import '../services/marketplace_service.dart';

class ItemDetailScreen extends ConsumerStatefulWidget {
  final int itemId;

  const ItemDetailScreen({super.key, required this.itemId});

  @override
  ConsumerState<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends ConsumerState<ItemDetailScreen> {
  ItemAtaModel? _item;
  bool _loading = true;
  double _quantidade = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final item =
          await ref.read(marketplaceServiceProvider).getItem(widget.itemId);
      setState(() {
        _item = item;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  void _addToCart() {
    if (_item == null) return;
    ref.read(cartProvider.notifier).addItem(_item!, quantidade: _quantidade);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Item adicionado ao carrinho')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Item não encontrado')),
      );
    }

    final item = _item!;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do Item')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.descricao,
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 16),
                    _detailRow('Fornecedor',
                        item.fornecedor?.razaoSocial ?? 'N/A'),
                    _detailRow('Nº Item', item.numeroItem),
                    _detailRow('Unidade', item.unidadeMedida),
                    if (item.marcaModelo != null)
                      _detailRow('Marca/Modelo', item.marcaModelo!),
                    _detailRow('Preço', formatCurrency(item.valorUnitario)),
                    _detailRow('Saldo disponível',
                        item.saldoDisponivel.toStringAsFixed(0)),
                    _detailRow('Quantidade total',
                        item.quantidadeTotal.toStringAsFixed(0)),
                    const Divider(height: 32),
                    Row(
                      children: [
                        const Text('Quantidade:'),
                        const SizedBox(width: 16),
                        IconButton(
                          onPressed: _quantidade > 1
                              ? () => setState(() => _quantidade--)
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          _quantidade.toStringAsFixed(0),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        IconButton(
                          onPressed: _quantidade < item.saldoDisponivel
                              ? () => setState(() => _quantidade++)
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: item.saldoDisponivel > 0 ? _addToCart : null,
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text('Adicionar ao Carrinho'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
