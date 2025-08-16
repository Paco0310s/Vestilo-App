import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vestilo_app/models/product.dart';
import 'package:vestilo_app/modules/sales/create_sale/create_sale_provider.dart';
import 'package:vestilo_app/modules/sales/create_sale/barcode_scanner_sheet.dart';
import 'package:vestilo_app/router/routes.dart';
import 'package:vestilo_app/utils/snackbar_util.dart';
import 'package:vestilo_app/widgets/app_colors.dart';
import 'package:vestilo_app/widgets/image_viewer.dart';

class CreateSaleView extends ConsumerWidget {
  const CreateSaleView({super.key});

  static const discountOptions = [0, 5, 10, 15, 20, 25, 30, 40, 50];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(createSaleFormProvider);
    final formNotifier = ref.read(createSaleFormProvider.notifier);
    final draft = ref.watch(saleDraftProvider);
    final draftNotifier = ref.read(saleDraftProvider.notifier);
    final assignedProducts = ref.watch(assignedProductsProvider);

    void addItem() {
      if (!form.isValid) {
        SnackbarUtil.showError(context, 'Completa la selección del producto y precio');
        return;
      }
      // Evitar duplicados por productId
      final exists = draft.items.any((it) => it.productId == form.productId);
      if (exists) {
        SnackbarUtil.showInfo(context, 'El producto ya está agregado');
        return;
      }
      draftNotifier.addFromForm(form);
      formNotifier.setProductIdManual(0); // reset simple
      SnackbarUtil.showSuccess(context, 'Producto agregado a la venta');
    }

    return Scaffold(
      backgroundColor: AppColors.kCreamColor,
      appBar: AppBar(
        title: const Text('Crear Venta'),
        actions: [
          if (!draft.isEmpty)
            IconButton(
              tooltip: 'Resumen',
              onPressed: () => Navigator.of(context).pushNamed(Routes.saleSummary),
              icon: const Icon(Icons.receipt_long_outlined, color: AppColors.kDarkOlive),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionCard(
            title: 'Seleccionar Producto',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('1. Lista de asignados', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                const Gap(8),
                assignedProducts.when(
                  data: (products) {
                    if (products.isEmpty) return const Text('Sin productos asignados');
                    return SizedBox(
                      height: 120, // Aumentamos altura para la imagen
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: products.length,
                        separatorBuilder: (_, __) => const Gap(8),
                        itemBuilder: (c, i) {
                          final p = products[i];
                          final selected = form.productId == p.id;
                          return _ProductCard(product: p, isSelected: selected, onTap: () => formNotifier.setProduct(p));
                        },
                      ),
                    );
                  },
                  loading: () => const LinearProgressIndicator(),
                  error: (e, st) => Text('Error: $e'),
                ),
                const Gap(16),
                Text('2. Ingreso manual ID', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                const Gap(8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(prefixIcon: Icon(Icons.tag), hintText: 'ID Producto'),
                        keyboardType: TextInputType.number,
                        onChanged: (v) {
                          final id = int.tryParse(v);
                          if (id != null) formNotifier.setProductIdManual(id);
                        },
                      ),
                    ),
                    IconButton(
                      tooltip: 'Escanear código (usa productId)',
                      icon: const Icon(Icons.qr_code_scanner),
                      onPressed: () async {
                        // Abre hoja de escaneo; el código escaneado se tratará como productId directo (Code 39 impreso = id)
                        await showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.white,
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                          builder: (_) => BarcodeScannerSheet(
                            onCode: (code) {
                              final id = int.tryParse(code);
                              if (id == null) {
                                SnackbarUtil.showError(context, 'Código inválido: $code');
                                return;
                              }
                              // Intentar encontrar el producto ya cargado en asignados
                              final products = ref.read(assignedProductsProvider).maybeWhen(data: (list) => list, orElse: () => const []);
                              final match = products.where((p) => p.id == id).toList();
                              if (match.isNotEmpty) {
                                formNotifier.setProduct(match.first);
                                SnackbarUtil.showSuccess(context, 'Producto seleccionado: ${match.first.name}');
                              } else {
                                formNotifier.setProductIdManual(id);
                                SnackbarUtil.showInfo(context, 'ID leído: $id (no está en asignados)');
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
                if (form.selectedProduct != null) ...[
                  const Gap(8),
                  Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const Gap(6),
                      Expanded(child: Text('Seleccionado: ${form.selectedProduct!.name}')),
                      Text('\$${form.basePrice!.toStringAsFixed(2)}'),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const Gap(20),
          _SectionCard(
            title: 'Precio y Descuento',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Aplicar descuento rápido', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                const Gap(8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final d in discountOptions)
                      FilterChip(
                        label: Text('$d%'),
                        selected: form.discountPercent == d && form.manualPrice == null,
                        onSelected: (_) => formNotifier.setDiscountPercent(d.toDouble()),
                      ),
                  ],
                ),
                const Gap(16),
                Text('O precio manual', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                const Gap(8),
                TextField(
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.attach_money), hintText: 'Precio final (puede ser 0)'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (v) {
                    if (v.isEmpty) {
                      formNotifier.setManualPrice(null);
                      return;
                    }
                    final price = double.tryParse(v.replaceAll(',', '.'));
                    if (price != null && price >= 0) {
                      formNotifier.setManualPrice(price);
                    }
                  },
                ),
                const Gap(12),
                if (form.computedFinalPrice != null)
                  Row(
                    children: [
                      const Icon(Icons.sell_outlined, size: 18),
                      const Gap(6),
                      Text('Final: ', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                      Text('\$${form.computedFinalPrice!.toStringAsFixed(2)}'),
                      const Gap(12),
                      if (form.discountPercent > 0) Text('(-${form.discountPercent.toStringAsFixed(0)}%)', style: const TextStyle(color: Colors.red)),
                    ],
                  ),
              ],
            ),
          ),
          const Gap(24),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton.icon(
              onPressed: form.isValid ? addItem : null,
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Agregar a la venta'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.kWarmTan.withAlpha(500),
                foregroundColor: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const Gap(32),
          _SectionCard(
            title: 'Productos en la venta',
            child: draft.isEmpty
                ? const Text('Aún no has agregado productos')
                : Column(
                    children: [
                      for (int i = 0; i < draft.items.length; i++)
                        Dismissible(
                          key: ValueKey('sale-item-${draft.items[i].productId}'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(color: Colors.red.shade400, borderRadius: BorderRadius.circular(8)),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (_) => draftNotifier.removeAt(i),
                          child: _SaleItemCard(
                            item: draft.items[i],
                            onDelete: () => draftNotifier.removeAt(i),
                            assignedProducts: assignedProducts.maybeWhen(data: (products) => products, orElse: () => []),
                          ),
                        ),
                      const Divider(),
                      _RowKV(label: 'Subtotal', value: draft.subtotal),
                      _RowKV(label: 'Descuento', value: draft.totalDiscount, valueColor: Colors.red),
                      _RowKV(label: 'Total', value: draft.total, bold: true),
                      const Gap(12),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: draft.isEmpty ? null : () => Navigator.of(context).pushNamed(Routes.saleSummary),
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('Continuar al resumen'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.kEarthBrown,
                            foregroundColor: Colors.white,
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
          const Divider(),
          child,
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final bool isSelected;
  final VoidCallback onTap;

  const _ProductCard({required this.product, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isSelected ? AppColors.kInfo : Colors.grey.shade300, width: isSelected ? 2 : 1),
        color: isSelected ? AppColors.kInfo.withOpacity(0.1) : Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Imagen del producto
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: product.firstImageUrl != null
                    ? GestureDetector(
                        onTap: () {
                          // Abrir imagen en pantalla completa
                          ImageViewer.open(context, product.firstImageUrl!, heroTag: 'product-${product.id}-image');
                        },
                        child: Hero(
                          tag: 'product-${product.id}-image',
                          child: Image.network(
                            product.firstImageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.image_not_supported, color: Colors.grey),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(color: Colors.grey.shade200, child: const CircularProgressIndicator());
                            },
                          ),
                        ),
                      )
                    : Container(
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.image, color: Colors.grey),
                      ),
              ),
            ),
          ),
          // Nombre del producto
          Expanded(
            flex: 1,
            child: GestureDetector(
              onTap: onTap, // Solo la parte del nombre selecciona el producto
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Text(
                  product.name,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? AppColors.kInfo : Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RowKV extends StatelessWidget {
  final String label;
  final double value;
  final bool bold;
  final Color? valueColor;
  const _RowKV({required this.label, required this.value, this.bold = false, this.valueColor});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            '\$${value.toStringAsFixed(2)}',
            style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, color: valueColor),
          ),
        ],
      ),
    );
  }
}

class _SaleItemCard extends StatelessWidget {
  final dynamic item; // SaleItem
  final VoidCallback onDelete;
  final List<Product> assignedProducts;

  const _SaleItemCard({required this.item, required this.onDelete, required this.assignedProducts});

  @override
  Widget build(BuildContext context) {
    // Buscar el producto en la lista de asignados para obtener la imagen
    Product? product;
    try {
      product = assignedProducts.firstWhere((p) => p.id == item.productId);
    } catch (e) {
      product = null;
    }

    final imageUrl = product?.firstImageUrl;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.grey.shade200),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: imageUrl != null
              ? GestureDetector(
                  onTap: () {
                    // Abrir imagen en pantalla completa
                    ImageViewer.open(context, imageUrl, heroTag: 'sale-item-${item.productId}-image');
                  },
                  child: Hero(
                    tag: 'sale-item-${item.productId}-image',
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.image_not_supported, color: Colors.grey);
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const CircularProgressIndicator();
                      },
                    ),
                  ),
                )
              : const Icon(Icons.image, color: Colors.grey),
        ),
      ),
      title: Text(item.productName),
      subtitle: Text('Desc: ${item.discountPercent.toStringAsFixed(1)}%'),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('\$${item.finalPrice.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
          const Gap(4),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            onPressed: onDelete,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Eliminar',
          ),
        ],
      ),
    );
  }
}
