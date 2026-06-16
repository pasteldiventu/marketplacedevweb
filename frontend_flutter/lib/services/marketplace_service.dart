import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/item_ata.dart';
import '../models/paginated.dart';
import '../models/pedido.dart';
import 'api_client.dart';

final marketplaceServiceProvider = Provider<MarketplaceService>((ref) {
  return MarketplaceService(ref.watch(dioProvider));
});

class MarketplaceService {
  final Dio _dio;

  MarketplaceService(this._dio);

  Future<PaginatedResponse<ItemAtaModel>> listItens({
    int page = 1,
    String? descricao,
    int? fornecedorId,
    double? precoMin,
    double? precoMax,
  }) {
    return _dio.getData(
      '/itens',
      queryParameters: {
        'page': page,
        'size': 20,
        if (descricao != null && descricao.isNotEmpty) 'descricao': descricao,
        if (fornecedorId != null) 'fornecedor_id': fornecedorId,
        if (precoMin != null) 'preco_min': precoMin,
        if (precoMax != null) 'preco_max': precoMax,
      },
      parser: (data) => PaginatedResponse.fromJson(
        data as Map<String, dynamic>,
        (json) => ItemAtaModel.fromJson(json),
      ),
    );
  }

  Future<ItemAtaModel> getItem(int id) {
    return _dio.getData(
      '/itens/$id',
      parser: (data) => ItemAtaModel.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<PaginatedResponse<ItemAtaModel>> listMeusItens({int page = 1}) {
    return _dio.getData(
      '/itens/meus',
      queryParameters: {'page': page, 'size': 20},
      parser: (data) => PaginatedResponse.fromJson(
        data as Map<String, dynamic>,
        (json) => ItemAtaModel.fromJson(json),
      ),
    );
  }

  Future<PedidoModel> criarPedido(List<Map<String, dynamic>> itens) {
    return _dio.postData(
      '/pedidos',
      data: {'itens': itens},
      parser: (data) => PedidoModel.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<PaginatedResponse<PedidoModel>> meusPedidos({int page = 1}) {
    return _dio.getData(
      '/pedidos/meus',
      queryParameters: {'page': page, 'size': 20},
      parser: (data) => PaginatedResponse.fromJson(
        data as Map<String, dynamic>,
        (json) => PedidoModel.fromJson(json),
      ),
    );
  }

  Future<PaginatedResponse<PedidoModel>> listPedidosAdmin({
    int page = 1,
    String? status,
  }) {
    return _dio.getData(
      '/pedidos',
      queryParameters: {
        'page': page,
        'size': 20,
        if (status != null) 'status': status,
      },
      parser: (data) => PaginatedResponse.fromJson(
        data as Map<String, dynamic>,
        (json) => PedidoModel.fromJson(json),
      ),
    );
  }

  Future<PaginatedResponse<PedidoModel>> pedidosFornecedor({int page = 1}) {
    return _dio.getData(
      '/pedidos/fornecedor',
      queryParameters: {'page': page, 'size': 20},
      parser: (data) => PaginatedResponse.fromJson(
        data as Map<String, dynamic>,
        (json) => PedidoModel.fromJson(json),
      ),
    );
  }

  Future<PedidoModel> aprovarPedido(int id) {
    return _dio.patchData(
      '/pedidos/$id/aprovar',
      parser: (data) => PedidoModel.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<PedidoModel> rejeitarPedido(int id) {
    return _dio.patchData(
      '/pedidos/$id/rejeitar',
      parser: (data) => PedidoModel.fromJson(data as Map<String, dynamic>),
    );
  }
}
