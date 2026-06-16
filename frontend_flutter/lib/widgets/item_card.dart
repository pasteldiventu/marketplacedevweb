import 'package:flutter/material.dart';

import '../core/formatters.dart';

class ItemCard extends StatelessWidget {
  final String descricao;
  final String fornecedor;
  final double preco;
  final double saldo;
  final VoidCallback onTap;

  const ItemCard({
    super.key,
    required this.descricao,
    required this.fornecedor,
    required this.preco,
    required this.saldo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                descricao,
                style: Theme.of(context).textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(fornecedor, style: Theme.of(context).textTheme.bodySmall),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formatCurrency(preco),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Chip(
                    label: Text('Saldo: ${saldo.toStringAsFixed(0)}'),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
