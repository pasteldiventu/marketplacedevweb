import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/pedido.dart';

class PedidoCard extends StatelessWidget {
  final PedidoModel pedido;
  final VoidCallback? onAprovar;
  final VoidCallback? onRejeitar;
  final bool showActions;

  const PedidoCard({
    super.key,
    required this.pedido,
    this.onAprovar,
    this.onRejeitar,
    this.showActions = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Pedido #${pedido.id}',
                    style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                Chip(
                  label: Text(statusLabel(pedido.status)),
                  backgroundColor: statusColor(pedido.status).withValues(alpha: 0.15),
                  labelStyle: TextStyle(color: statusColor(pedido.status)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(formatDate(pedido.createdAt),
                style: Theme.of(context).textTheme.bodySmall),
            const Divider(height: 24),
            ...pedido.itens.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${item.quantidade.toStringAsFixed(0)}x ${item.itemAta?.descricao ?? "Item #${item.itemAtaId}"}',
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Total: ${formatCurrency(pedido.valorTotal)}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (showActions && pedido.status == 'PENDENTE') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onAprovar,
                      icon: const Icon(Icons.check),
                      label: const Text('Aprovar'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onRejeitar,
                      icon: const Icon(Icons.close),
                      label: const Text('Rejeitar'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
