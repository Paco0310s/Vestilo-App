import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/models/earnings.dart';
import 'package:vestilo_app/services/earnings_service.dart';

// Estado para las estadísticas de ganancias
class EarningsState {
  final bool isLoading;
  final EarningsResponse? earnings;
  final String? error;
  final String currentPeriod;

  EarningsState({this.isLoading = false, this.earnings, this.error, this.currentPeriod = 'month'});

  EarningsState copyWith({bool? isLoading, EarningsResponse? earnings, String? error, String? currentPeriod}) {
    return EarningsState(
      isLoading: isLoading ?? this.isLoading,
      earnings: earnings ?? this.earnings,
      error: error,
      currentPeriod: currentPeriod ?? this.currentPeriod,
    );
  }
}

// Proveedor de estadísticas de ganancias
class EarningsNotifier extends Notifier<EarningsState> {
  @override
  EarningsState build() {
    return EarningsState();
  }

  // Cargar estadísticas de ganancias
  Future<void> loadEarnings({String period = 'month'}) async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null, currentPeriod: period);

    final result = await EarningsService.getMyEarnings(period: period);

    result.when(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (earnings) => state = state.copyWith(isLoading: false, earnings: earnings),
    );
  }

  // Cambiar período y recargar
  Future<void> changePeriod(String period) async {
    await loadEarnings(period: period);
  }

  // Refrescar estadísticas
  Future<void> refreshEarnings() async {
    await loadEarnings(period: state.currentPeriod);
  }
}

// Proveedor global
final earningsProvider = NotifierProvider<EarningsNotifier, EarningsState>(EarningsNotifier.new);
