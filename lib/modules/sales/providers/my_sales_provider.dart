import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/models/my_sales.dart';
import 'package:vestilo_app/services/my_sales_service.dart';

// Estado para las ventas del usuario
class MySalesState {
  final bool isLoading;
  final List<MySale> sales;
  final String? error;
  final MySalesPagination? pagination;
  final bool hasReachedMax;

  MySalesState({this.isLoading = false, this.sales = const [], this.error, this.pagination, this.hasReachedMax = false});

  MySalesState copyWith({bool? isLoading, List<MySale>? sales, String? error, MySalesPagination? pagination, bool? hasReachedMax}) {
    return MySalesState(
      isLoading: isLoading ?? this.isLoading,
      sales: sales ?? this.sales,
      error: error,
      pagination: pagination ?? this.pagination,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}

// Proveedor de las ventas del usuario
class MySalesNotifier extends Notifier<MySalesState> {
  @override
  MySalesState build() {
    return MySalesState();
  }

  // Cargar primera página de ventas
  Future<void> loadMySales() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    final result = await MySalesService.getMySales(page: 1, limit: 20);

    result.when(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (response) => state = state.copyWith(isLoading: false, sales: response.data, pagination: response.pagination, hasReachedMax: response.data.length < 20),
    );
  }

  // Cargar más ventas (paginación)
  Future<void> loadMoreSales() async {
    if (state.isLoading || state.hasReachedMax) return;

    final currentPage = state.pagination?.page ?? 1;
    final nextPage = currentPage + 1;

    state = state.copyWith(isLoading: true);

    final result = await MySalesService.getMySales(page: nextPage, limit: 20);

    result.when(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (response) => state = state.copyWith(
        isLoading: false,
        sales: [...state.sales, ...response.data],
        pagination: response.pagination,
        hasReachedMax: response.data.length < 20,
      ),
    );
  }

  // Refrescar lista de ventas
  Future<void> refreshSales() async {
    state = MySalesState(); // Reset state
    await loadMySales();
  }
}

// Proveedor global
final mySalesProvider = NotifierProvider<MySalesNotifier, MySalesState>(MySalesNotifier.new);
