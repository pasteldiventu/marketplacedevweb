import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/breakpoints.dart';
import '../models/item_ata.dart';
import '../providers/auth_provider.dart';
import '../services/marketplace_service.dart';
import '../widgets/app_shell.dart';
import '../widgets/item_card.dart';

class CatalogoScreen extends ConsumerStatefulWidget {
  const CatalogoScreen({super.key});

  @override
  ConsumerState<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends ConsumerState<CatalogoScreen> {
  final _searchController = TextEditingController();
  List<ItemAtaModel> _itens = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadItens();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadItens({String? search}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await ref.read(marketplaceServiceProvider).listItens(
            descricao: search,
          );
      setState(() => _itens = result.items);
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('ApiException: ', ''));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = AppBreakpoints.isWide(context);
    final crossAxisCount = isWide ? 3 : 1;

    return AppShell(
      currentPath: '/catalogo',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Catálogo de Itens'),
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
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar por descrição...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      _loadItens();
                    },
                  ),
                ),
                onSubmitted: (value) => _loadItens(search: value),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(child: Text(_error!))
                      : _itens.isEmpty
                          ? const Center(child: Text('Nenhum item encontrado'))
                          : RefreshIndicator(
                              onRefresh: () => _loadItens(
                                search: _searchController.text.isEmpty
                                    ? null
                                    : _searchController.text,
                              ),
                              child: GridView.builder(
                                padding: const EdgeInsets.all(16),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  childAspectRatio: isWide ? 1.4 : 2.2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                                itemCount: _itens.length,
                                itemBuilder: (_, i) {
                                  final item = _itens[i];
                                  return ItemCard(
                                    descricao: item.descricao,
                                    fornecedor:
                                        item.fornecedor?.razaoSocial ?? 'N/A',
                                    preco: item.valorUnitario,
                                    saldo: item.saldoDisponivel,
                                    onTap: () =>
                                        context.go('/catalogo/${item.id}'),
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
