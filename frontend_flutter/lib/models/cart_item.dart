class CartItem {
  final int itemAtaId;
  final String descricao;
  final String fornecedor;
  final double valorUnitario;
  final double saldoDisponivel;
  double quantidade;

  CartItem({
    required this.itemAtaId,
    required this.descricao,
    required this.fornecedor,
    required this.valorUnitario,
    required this.saldoDisponivel,
    this.quantidade = 1,
  });

  double get subtotal => quantidade * valorUnitario;
}
