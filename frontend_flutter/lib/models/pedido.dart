import 'item_ata.dart';

class PedidoItemModel {
  final int id;
  final int itemAtaId;
  final double quantidade;
  final double valorUnitario;
  final ItemAtaModel? itemAta;

  const PedidoItemModel({
    required this.id,
    required this.itemAtaId,
    required this.quantidade,
    required this.valorUnitario,
    this.itemAta,
  });

  factory PedidoItemModel.fromJson(Map<String, dynamic> json) => PedidoItemModel(
        id: json['id'] as int,
        itemAtaId: json['item_ata_id'] as int,
        quantidade: _toDouble(json['quantidade']),
        valorUnitario: _toDouble(json['valor_unitario']),
        itemAta: json['item_ata'] != null
            ? ItemAtaModel.fromJson(json['item_ata'] as Map<String, dynamic>)
            : null,
      );

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.parse(value.toString());
  }

  double get subtotal => quantidade * valorUnitario;
}

class PedidoModel {
  final int id;
  final int userId;
  final String status;
  final double valorTotal;
  final DateTime createdAt;
  final List<PedidoItemModel> itens;

  const PedidoModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.valorTotal,
    required this.createdAt,
    required this.itens,
  });

  factory PedidoModel.fromJson(Map<String, dynamic> json) => PedidoModel(
        id: json['id'] as int,
        userId: json['user_id'] as int,
        status: json['status'] as String,
        valorTotal: _toDouble(json['valor_total']),
        createdAt: DateTime.parse(json['created_at'] as String),
        itens: (json['itens'] as List<dynamic>? ?? [])
            .map((e) => PedidoItemModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.parse(value.toString());
  }
}
