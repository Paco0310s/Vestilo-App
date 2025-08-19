import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/models/my_sales.dart';
import 'package:vestilo_app/modules/sales/providers/my_sales_provider.dart';
import 'package:vestilo_app/functions/format_money.dart';

class MySalesView extends ConsumerStatefulWidget {
  static const String name = 'my-sales';

  const MySalesView({Key? key}) : super(key: key);

  @override
  ConsumerState<MySalesView> createState() => _MySalesViewState();
}

class _MySalesViewState extends ConsumerState<MySalesView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    // Cargar ventas al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(mySalesProvider.notifier).loadMySales();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(mySalesProvider.notifier).loadMoreSales();
    }
  }

  @override
  Widget build(BuildContext context) {
    final salesState = ref.watch(mySalesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mis Ventas')),
      body: RefreshIndicator(onRefresh: () => ref.read(mySalesProvider.notifier).refreshSales(), child: _buildBody(salesState)),
    );
  }

  Widget _buildBody(MySalesState state) {
    if (state.sales.isEmpty && state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.sales.isEmpty && state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              'Error al cargar las ventas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            Text(
              state.error!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: () => ref.read(mySalesProvider.notifier).refreshSales(), child: const Text('Reintentar')),
          ],
        ),
      );
    }

    if (state.sales.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No tienes ventas registradas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            Text(
              'Cuando realices tu primera venta aparecerá aquí',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: state.sales.length + (state.isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == state.sales.length) {
          return const Center(
            child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
          );
        }

        return _buildSaleCard(state.sales[index]);
      },
    );
  }

  Widget _buildSaleCard(MySale sale) {
    final soldAt = sale.soldAt;
    final formattedDate =
        '${soldAt.day.toString().padLeft(2, '0')}/${soldAt.month.toString().padLeft(2, '0')}/${soldAt.year} ${soldAt.hour.toString().padLeft(2, '0')}:${soldAt.minute.toString().padLeft(2, '0')}';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con fecha y total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Venta #${sale.id}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF2C3E50)),
                ),
                Text(
                  formatMoney(sale.totalAmount),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF27AE60)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Fecha y comisión
            Row(
              children: [
                Icon(Icons.schedule, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(formattedDate, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                const Spacer(),
                if (sale.commission != null) ...[
                  Icon(Icons.monetization_on, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text('Comisión: ${formatMoney(sale.commission!)}', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // Lista de productos
            ...sale.products.map((product) => _buildProductItem(product, sale.salePrice)),
          ],
        ),
      ),
    );
  }

  Widget _buildProductItem(MySaleProduct product, double salePrice) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Row(
        children: [
          // Imagen del producto
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey.shade100,
              border: Border.all(color: Colors.grey.shade200, width: 1),
            ),
            child: product.imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      product.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.image_not_supported, color: Colors.grey.shade400, size: 24);
                      },
                    ),
                  )
                : Icon(Icons.image_not_supported, color: Colors.grey.shade400, size: 24),
          ),
          const SizedBox(width: 12),

          // Información del producto
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF2C3E50)),
                ),
                if (product.color != null || product.size != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (product.color != null) ...[
                        Text('Color: ${product.color}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                        if (product.size != null) const SizedBox(width: 8),
                      ],
                      if (product.size != null) Text('Talla: ${product.size}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                  ),
                ],
                // Mostrar precio de venta
                const SizedBox(height: 4),
                Text(
                  formatMoney(salePrice),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF27AE60)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
