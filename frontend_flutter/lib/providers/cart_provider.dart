import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/cart_item.dart';
import '../models/item_ata.dart';

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(ItemAtaModel item, {double quantidade = 1}) {
    final existing = state.indexWhere((c) => c.itemAtaId == item.id);
    if (existing >= 0) {
      final updated = List<CartItem>.from(state);
      final newQty = updated[existing].quantidade + quantidade;
      if (newQty <= item.saldoDisponivel) {
        updated[existing].quantidade = newQty;
        state = updated;
      }
    } else {
      state = [
        ...state,
        CartItem(
          itemAtaId: item.id,
          descricao: item.descricao,
          fornecedor: item.fornecedor?.razaoSocial ?? 'N/A',
          valorUnitario: item.valorUnitario,
          saldoDisponivel: item.saldoDisponivel,
          quantidade: quantidade,
        ),
      ];
    }
  }

  void updateQuantity(int itemAtaId, double quantidade) {
    state = state.map((item) {
      if (item.itemAtaId == itemAtaId) {
        final qty = quantidade.clamp(1, item.saldoDisponivel).toDouble();
        return CartItem(
          itemAtaId: item.itemAtaId,
          descricao: item.descricao,
          fornecedor: item.fornecedor,
          valorUnitario: item.valorUnitario,
          saldoDisponivel: item.saldoDisponivel,
          quantidade: qty,
        );
      }
      return item;
    }).toList();
  }

  void removeItem(int itemAtaId) {
    state = state.where((c) => c.itemAtaId != itemAtaId).toList();
  }

  void clear() => state = [];

  double get total => state.fold(0, (sum, item) => sum + item.subtotal);

  int get itemCount => state.length;
}
