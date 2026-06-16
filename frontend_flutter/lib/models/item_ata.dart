import 'fornecedor.dart';

class ItemAtaModel {
  final int id;
  final int ataId;
  final int fornecedorId;
  final String numeroItem;
  final String descricao;
  final String unidadeMedida;
  final String? marcaModelo;
  final double quantidadeTotal;
  final double saldoDisponivel;
  final double valorUnitario;
  final FornecedorModel? fornecedor;
  final double? consumo;

  const ItemAtaModel({
    required this.id,
    required this.ataId,
    required this.fornecedorId,
    required this.numeroItem,
    required this.descricao,
    required this.unidadeMedida,
    this.marcaModelo,
    required this.quantidadeTotal,
    required this.saldoDisponivel,
    required this.valorUnitario,
    this.fornecedor,
    this.consumo,
  });

  factory ItemAtaModel.fromJson(Map<String, dynamic> json) => ItemAtaModel(
        id: json['id'] as int,
        ataId: json['ata_id'] as int,
        fornecedorId: json['fornecedor_id'] as int,
        numeroItem: json['numero_item'] as String,
        descricao: json['descricao'] as String,
        unidadeMedida: json['unidade_medida'] as String,
        marcaModelo: json['marca_modelo'] as String?,
        quantidadeTotal: _toDouble(json['quantidade_total']),
        saldoDisponivel: _toDouble(json['saldo_disponivel']),
        valorUnitario: _toDouble(json['valor_unitario']),
        fornecedor: json['fornecedor'] != null
            ? FornecedorModel.fromJson(json['fornecedor'] as Map<String, dynamic>)
            : null,
        consumo: json['consumo'] != null ? _toDouble(json['consumo']) : null,
      );

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.parse(value.toString());
  }
}
