import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/models/earnings.dart';
import 'package:vestilo_app/modules/earnings/providers/earnings_provider.dart';
import 'package:vestilo_app/functions/format_money.dart';
import 'package:vestilo_app/widgets/app_colors.dart';

class EarningsView extends ConsumerStatefulWidget {
  static const String name = 'earnings';

  const EarningsView({Key? key}) : super(key: key);

  @override
  ConsumerState<EarningsView> createState() => _EarningsViewState();
}

class _EarningsViewState extends ConsumerState<EarningsView> {
  final List<String> periods = ['today', 'week', 'month', 'year'];
  final Map<String, String> periodLabels = {'today': 'Hoy', 'week': 'Semana', 'month': 'Mes', 'year': 'Año'};

  @override
  void initState() {
    super.initState();

    // Cargar estadísticas al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(earningsProvider.notifier).loadEarnings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final earningsState = ref.watch(earningsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mis Ganancias')),
      body: RefreshIndicator(onRefresh: () => ref.read(earningsProvider.notifier).refreshEarnings(), child: _buildBody(earningsState)),
    );
  }

  Widget _buildBody(EarningsState state) {
    if (state.isLoading && state.earnings == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.earnings == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              'Error al cargar las estadísticas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            Text(
              state.error!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: () => ref.read(earningsProvider.notifier).refreshEarnings(), child: const Text('Reintentar')),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Comisiones pendientes
          if (state.earnings != null) ...[
            _buildPendingCommissionCard(state.earnings!.summary.pendingCommission),
            const SizedBox(height: 16),

            // Selector de período
            _buildPeriodSelector(state),
            const SizedBox(height: 16),

            // Tarjetas de resumen
            _buildSummaryCards(state.earnings!.summary),
            const SizedBox(height: 16),

            // Métodos de pago
            _buildPaymentMethodsCard(state.earnings!.paymentMethods),
            const SizedBox(height: 16),

            // Ventas recientes
            _buildRecentSalesCard(state.earnings!.recentSales),
          ],
        ],
      ),
    );
  }

  Widget _buildPeriodSelector(EarningsState state) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Período',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade800),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: periods.length,
                itemBuilder: (context, index) {
                  final period = periods[index];
                  final isSelected = state.currentPeriod == period;

                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(periodLabels[period]!),
                      selected: isSelected,
                      onSelected: state.isLoading
                          ? null
                          : (_) {
                              ref.read(earningsProvider.notifier).changePeriod(period);
                            },
                      backgroundColor: Colors.grey.shade100,
                      selectedColor: AppColors.kEarthBrown,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey.shade700,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards(EarningsSummary summary) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildSummaryCard('Ventas', summary.totalSales.toString(), Icons.shopping_cart, const Color(0xFF3498DB))),
            const SizedBox(width: 8),
            Expanded(child: _buildSummaryCard('Ingresos', formatMoney(summary.totalRevenue), Icons.attach_money, const Color(0xFF27AE60))),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _buildSummaryCard('Comisión', formatMoney(summary.totalCommission), Icons.monetization_on, const Color(0xFFF39C12))),
            const SizedBox(width: 8),
            Expanded(child: _buildSummaryCard('Promedio', formatMoney(summary.averageSaleAmount), Icons.trending_up, const Color(0xFF9B59B6))),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, size: 20, color: color),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodsCard(Map<String, int> paymentMethods) {
    final Map<String, String> methodLabels = {'cash': 'Efectivo', 'card': 'Tarjeta', 'transfer': 'Transferencia', 'unknown': 'Sin especificar'};

    final Map<String, IconData> methodIcons = {
      'cash': Icons.money,
      'card': Icons.credit_card,
      'transfer': Icons.account_balance,
      'unknown': Icons.help_outline,
    };

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Métodos de Pago',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade800),
            ),
            const SizedBox(height: 12),
            ...paymentMethods.entries.map((entry) {
              final method = entry.key;
              final count = entry.value;
              final label = methodLabels[method] ?? method;
              final icon = methodIcons[method] ?? Icons.payment;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(label, style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        count.toString(),
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentSalesCard(List<RecentSale> recentSales) {
    if (recentSales.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ventas Recientes',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade800),
            ),
            const SizedBox(height: 12),
            ...recentSales.map((sale) => _buildRecentSaleItem(sale)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentSaleItem(RecentSale sale) {
    final soldAt = sale.soldAt;
    final formattedDate =
        '${soldAt.day.toString().padLeft(2, '0')}/${soldAt.month.toString().padLeft(2, '0')} ${soldAt.hour.toString().padLeft(2, '0')}:${soldAt.minute.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sale.productName ?? 'Producto sin nombre',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF2C3E50)),
                ),
                const SizedBox(height: 4),
                Text(formattedDate, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatMoney(sale.amount),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF27AE60)),
              ),
              if (sale.commission != null) ...[
                const SizedBox(height: 2),
                Text('Com: ${formatMoney(sale.commission!)}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPendingCommissionCard(double pendingCommission) {
    return Card(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.payments_outlined, size: 32, color: AppColors.kWarmTan),
            const SizedBox(height: 12),
            Text(
              'Comisiones Pendientes',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade800),
            ),
            const SizedBox(height: 8),
            Text(
              formatMoney(pendingCommission),
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.kWarmTan),
            ),
            const SizedBox(height: 4),
            Text('Total por cobrar', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}
