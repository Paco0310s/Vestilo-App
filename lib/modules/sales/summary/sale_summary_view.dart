import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vestilo_app/modules/sales/create_sale/create_sale_provider.dart';
import 'package:vestilo_app/modules/sales/sale_models.dart';
import 'package:vestilo_app/services/sale_service.dart';
import 'package:vestilo_app/services/storage_service.dart';
import 'package:vestilo_app/config/app_config.dart';
import 'package:vestilo_app/services/product_service.dart';
import 'package:vestilo_app/models/product.dart';
import 'package:vestilo_app/utils/snackbar_util.dart';
import 'package:vestilo_app/widgets/app_colors.dart';
import 'package:vestilo_app/widgets/image_viewer.dart';

class SaleSummaryView extends ConsumerWidget {
  const SaleSummaryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(saleDraftProvider);
    final draftNotifier = ref.read(saleDraftProvider.notifier);
    final assignedProducts = ref.watch(assignedProductsProvider);

    return Scaffold(
      backgroundColor: AppColors.kCreamColor,
      appBar: AppBar(title: const Text('Resumen de Venta')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: draft.isEmpty
            ? const Center(child: Text('No hay productos en la venta'))
            : Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      itemCount: draft.items.length,
                      separatorBuilder: (_, __) => const Gap(12),
                      itemBuilder: (context, index) {
                        final item = draft.items[index];
                        return _SaleSummaryCard(
                          item: item,
                          assignedProducts: assignedProducts.maybeWhen(data: (products) => products, orElse: () => []),
                        );
                      },
                    ),
                  ),
                  const Gap(16),
                  // Resumen de totales en una card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _RowKV(label: 'Subtotal', value: draft.subtotal),
                          _RowKV(label: 'Descuento', value: draft.totalDiscount, valueColor: Colors.red),
                          const Divider(height: 20),
                          _RowKV(label: 'Total', value: draft.total, bold: true),
                        ],
                      ),
                    ),
                  ),
                  const Gap(20),
                  // Método de pago en una card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Método de Pago', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
                          const Gap(12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final m in PaymentMethod.values)
                                ChoiceChip(
                                  label: Text(m.displayName),
                                  selected: draft.paymentMethod == m,
                                  onSelected: (_) => draftNotifier.setPaymentMethod(m),
                                  selectedColor: AppColors.kWarmTan,
                                  checkmarkColor: AppColors.kCreamColor,
                                ),
                            ],
                          ),
                          const Gap(8),
                          Row(
                            children: [
                              Icon(Icons.payment, size: 16, color: Colors.grey.shade600),
                              const Gap(6),
                              Text(
                                'Seleccionado: ${draft.paymentMethod.displayName}',
                                style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Gap(24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: draft.isEmpty
                          ? null
                          : () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text('Confirmar Venta'),
                                  content: Text('Registrar ${draft.items.length} productos con método ${draft.paymentMethod.displayName}?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                                    ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirmar')),
                                  ],
                                ),
                              );
                              if (confirm != true) return;

                              // Obtener userId almacenado (asumiendo token decode guardado, placeholder: 1 si no existe)
                              final userId = StorageService.getInt(AppConfig.userIdKey) ?? 1;

                              // Pre-validar en batch los estados
                              SnackbarUtil.showInfo(context, 'Validando productos...');
                              final ids = draft.items.map((e) => e.productId).toList();
                              final statusResp = await ProductService.getProductsStatus(ids);
                              final soldIds = <int>[];
                              final okIds = <int>[];
                              final proceed = statusResp.when(
                                (failure) {
                                  SnackbarUtil.showError(context, 'Error validando: ${failure.message}');
                                  return false;
                                },
                                (list) {
                                  for (final row in list) {
                                    final id = row['id'] as int;
                                    final status = row['status'] as String;
                                    if (status == ProductStatus.sold.value) {
                                      soldIds.add(id);
                                    } else {
                                      okIds.add(id);
                                    }
                                  }
                                  return true;
                                },
                              );
                              if (!proceed) return;
                              if (soldIds.isNotEmpty) {
                                await showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: const Text('Productos ya vendidos'),
                                    content: SingleChildScrollView(child: Text('IDs: ${soldIds.join(', ')}')),
                                    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))],
                                  ),
                                );
                                return;
                              }

                              SnackbarUtil.showInfo(context, 'Enviando ventas...');
                              final (success, failed, errors) = await SaleService.createSalesBatch(draft: draft, userId: userId);
                              if (failed == 0) {
                                SnackbarUtil.showSuccess(context, 'Se registraron $success ventas');
                                draftNotifier.clear();
                                Navigator.of(context).pop();
                              } else if (success == 0) {
                                // Mostrar detalle y sin reintento (no sabemos cuáles fallaron) -> sugerir reintentar todo
                                await showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: const Text('Falló el registro'),
                                    content: Text('Todas fallaron ($failed). Intenta de nuevo más tarde.'),
                                    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))],
                                  ),
                                );
                              } else {
                                // Ofrecer reintento de fallidos: revalidar y reintentar los que sigan no vendidos
                                await showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: const Text('Registro parcial'),
                                    content: Text('Parcial: $success ok / $failed error. ¿Reintentar los fallidos?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('No')),
                                      TextButton(
                                        onPressed: () async {
                                          Navigator.pop(context);
                                          final status2 = await ProductService.getProductsStatus(ids);
                                          final retryIds = <int>[];
                                          status2.when((f) {}, (rows) {
                                            for (final r in rows) {
                                              if (r['status'] != ProductStatus.sold.value) retryIds.add(r['id'] as int);
                                            }
                                          });
                                          if (retryIds.isEmpty) return;
                                          final retryDraft = SaleDraft(
                                            items: draft.items.where((it) => retryIds.contains(it.productId)).toList(),
                                            paymentMethod: draft.paymentMethod,
                                          );
                                          SnackbarUtil.showInfo(context, 'Reintentando ${retryDraft.items.length}...');
                                          final (s2, f2, _) = await SaleService.createSalesBatch(draft: retryDraft, userId: userId);
                                          if (f2 == 0) {
                                            SnackbarUtil.showSuccess(context, 'Listo: $s2 reintentadas');
                                            draftNotifier.clear();
                                            Navigator.of(context).pop();
                                          } else {
                                            SnackbarUtil.showError(context, 'Aún fallan $f2');
                                          }
                                        },
                                        child: const Text('Sí'),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            },
                      icon: const Icon(Icons.check_circle_outline),
                      label: Text('Confirmar Venta', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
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
          Expanded(
            child: Text(label, style: GoogleFonts.poppins(fontWeight: bold ? FontWeight.w600 : FontWeight.normal)),
          ),
          Text(
            '\$${value.toStringAsFixed(2)}',
            style: GoogleFonts.poppins(fontWeight: bold ? FontWeight.w700 : FontWeight.w500, color: valueColor),
          ),
        ],
      ),
    );
  }
}

class _SaleSummaryCard extends StatelessWidget {
  final dynamic item; // SaleItem
  final List<Product> assignedProducts;

  const _SaleSummaryCard({required this.item, required this.assignedProducts});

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

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Imagen del producto
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.grey.shade200),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: imageUrl != null
                    ? GestureDetector(
                        onTap: () {
                          // Abrir imagen en pantalla completa
                          ImageViewer.open(context, imageUrl, heroTag: 'summary-item-${item.productId}-image');
                        },
                        child: Hero(
                          tag: 'summary-item-${item.productId}-image',
                          child: Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.image_not_supported, color: Colors.grey);
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)));
                            },
                          ),
                        ),
                      )
                    : const Icon(Icons.image, color: Colors.grey),
              ),
            ),
            const Gap(16),
            // Información del producto
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.productName,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Gap(4),
                  if (item.discountPercent > 0) ...[
                    Row(
                      children: [
                        Text(
                          'Precio original: \$${item.originalPrice.toStringAsFixed(2)}',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600, decoration: TextDecoration.lineThrough),
                        ),
                      ],
                    ),
                    const Gap(2),
                    Text(
                      'Descuento: ${item.discountPercent.toStringAsFixed(1)}%',
                      style: GoogleFonts.poppins(fontSize: 12, color: Colors.red.shade600, fontWeight: FontWeight.w500),
                    ),
                  ] else ...[
                    Text('Sin descuento aplicado', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600)),
                  ],
                ],
              ),
            ),
            const Gap(16),
            // Precio final
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${item.finalPrice.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.kSuccess),
                ),
                const Gap(2),
                Text('Precio final', style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey.shade600)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
