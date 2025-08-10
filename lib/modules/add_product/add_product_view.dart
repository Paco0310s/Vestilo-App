import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vestilo_app/models/product.dart';
import 'package:vestilo_app/modules/add_product/add_product_provider.dart';
import 'package:vestilo_app/utils/snackbar_util.dart';
import 'package:vestilo_app/widgets/app_colors.dart';
import 'package:vestilo_app/widgets/app_form_field.dart';
import 'package:vestilo_app/widgets/image_picker_widget.dart';

class AddProductView extends ConsumerStatefulWidget {
  const AddProductView({super.key});

  @override
  ConsumerState<AddProductView> createState() => _AddProductViewState();
}

class _AddProductViewState extends ConsumerState<AddProductView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _colorController = TextEditingController();
  final _sizeController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _salePriceController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _colorController.dispose();
    _sizeController.dispose();
    _purchasePriceController.dispose();
    _salePriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addProductProvider);
    final notifier = ref.read(addProductProvider.notifier);

    // Mostrar error si existe
    ref.listen(addProductProvider, (previous, next) {
      if (next.error != null) {
        SnackbarUtil.showError(context, next.error!);
        notifier.clearError();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.kCreamColor,
      appBar: AppBar(
        // backgroundColor: AppColors.kWarmTan,
        // foregroundColor: AppColors.kWhite,
        // elevation: 0,
        title: Text('Agregar Producto'),
        actions: [
          if (state.isValid && !state.isLoading)
            TextButton.icon(
              onPressed: () async {
                if (_formKey.currentState?.validate() ?? false) {
                  await notifier.saveProduct();
                  if (mounted && ref.read(addProductProvider).error == null) {
                    SnackbarUtil.showSuccess(context, 'Producto guardado exitosamente');
                    Navigator.of(context).pop();
                  }
                }
              },
              icon: const Icon(Icons.check, color: AppColors.kWhite),
              label: Text(
                'Guardar',
                style: GoogleFonts.poppins(color: AppColors.kWhite, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con ícono
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.kWhite,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: AppColors.kDarkOlive.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(color: AppColors.kWarmTan, shape: BoxShape.circle),
                      child: const Icon(Icons.inventory_2_outlined, size: 32, color: AppColors.kWhite),
                    ),
                    const Gap(16),
                    Text(
                      'Nuevo Producto',
                      style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.kDarkOlive),
                    ),
                    const Gap(8),
                    Text(
                      'Completa la información del producto para agregarlo al inventario',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(fontSize: 14, color: AppColors.kCoolGray),
                    ),
                  ],
                ),
              ),

              const Gap(24),

              // Información básica
              _SectionCard(
                title: 'Información Básica',
                icon: Icons.info_outline,
                children: [
                  AppFormField(
                    label: 'Nombre del Producto',
                    hintText: 'Ej: Camiseta Nike Dry-Fit',
                    controller: _nameController,
                    required: true,
                    onChanged: notifier.updateName,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'El nombre es requerido';
                      }
                      return null;
                    },
                    prefixIcon: const Icon(Icons.shopping_bag_outlined, color: AppColors.kWarmTan),
                  ),
                  const Gap(16),
                  AppFormField(
                    label: 'Descripción',
                    hintText: 'Descripción detallada del producto (opcional)',
                    controller: _descriptionController,
                    maxLines: 3,
                    onChanged: notifier.updateDescription,
                    prefixIcon: const Icon(Icons.description_outlined, color: AppColors.kWarmTan),
                  ),
                ],
              ),

              const Gap(20),

              // Características
              _SectionCard(
                title: 'Características',
                icon: Icons.palette_outlined,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppFormField(
                          label: 'Color',
                          hintText: 'Ej: Azul marino',
                          controller: _colorController,
                          required: true,
                          onChanged: notifier.updateColor,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'El color es requerido';
                            }
                            return null;
                          },
                          prefixIcon: const Icon(Icons.color_lens_outlined, color: AppColors.kWarmTan),
                        ),
                      ),
                      const Gap(16),
                      Expanded(
                        child: AppFormField(
                          label: 'Talla',
                          hintText: 'Ej: M, L, XL',
                          controller: _sizeController,
                          onChanged: notifier.updateSize,
                          prefixIcon: const Icon(Icons.straighten_outlined, color: AppColors.kWarmTan),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const Gap(20),

              // Precios
              _SectionCard(
                title: 'Precios',
                icon: Icons.attach_money_outlined,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppFormField(
                          label: 'Precio de Compra',
                          hintText: '0.00',
                          controller: _purchasePriceController,
                          required: true,
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            final price = double.tryParse(value) ?? 0.0;
                            notifier.updatePurchasePrice(price);
                          },
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'El precio de compra es requerido';
                            }
                            final price = double.tryParse(value);
                            if (price == null || price <= 0) {
                              return 'Ingresa un precio válido';
                            }
                            return null;
                          },
                          prefixIcon: const Icon(Icons.shopping_cart_outlined, color: AppColors.kWarmTan),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                        ),
                      ),
                      const Gap(16),
                      Expanded(
                        child: AppFormField(
                          label: 'Precio de Venta',
                          hintText: '0.00',
                          controller: _salePriceController,
                          required: true,
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            final price = double.tryParse(value) ?? 0.0;
                            notifier.updateSalePrice(price);
                          },
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'El precio de venta es requerido';
                            }
                            final price = double.tryParse(value);
                            if (price == null || price <= 0) {
                              return 'Ingresa un precio válido';
                            }
                            return null;
                          },
                          prefixIcon: const Icon(Icons.sell_outlined, color: AppColors.kWarmTan),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const Gap(20),

              // Estado y método de pago
              _SectionCard(
                title: 'Estado y Pago',
                icon: Icons.settings_outlined,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppDropdownField<ProductStatus>(
                          label: 'Estado',
                          value: state.product.status,
                          required: true,
                          items: ProductStatus.values,
                          itemBuilder: (status) => status.displayName,
                          onChanged: (status) {
                            if (status != null) {
                              notifier.updateStatus(status);
                            }
                          },
                        ),
                      ),
                      const Gap(16),
                      Expanded(
                        child: AppDropdownField<PaymentMethod>(
                          label: 'Método de Pago',
                          value: state.product.paymethod,
                          required: true,
                          items: PaymentMethod.values,
                          itemBuilder: (method) => method.displayName,
                          onChanged: (method) {
                            if (method != null) {
                              notifier.updatePaymentMethod(method);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const Gap(20),

              // Imágenes
              _SectionCard(
                title: 'Imágenes',
                icon: Icons.photo_library_outlined,
                children: [ImagePickerWidget(images: state.product.images, onAddImage: notifier.addImage, onRemoveImage: notifier.removeImage, maxImages: 5)],
              ),

              const Gap(32),

              // Botón de guardar (móvil)
              if (MediaQuery.of(context).size.width < 600)
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: state.isLoading || !state.isValid
                        ? null
                        : () async {
                            if (_formKey.currentState?.validate() ?? false) {
                              await notifier.saveProduct();
                              if (mounted && ref.read(addProductProvider).error == null) {
                                SnackbarUtil.showSuccess(context, 'Producto guardado exitosamente');
                                Navigator.of(context).pop();
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.kWarmTan,
                      foregroundColor: AppColors.kWhite,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                    ),
                    child: state.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(AppColors.kWhite)),
                          )
                        : Text('Guardar Producto', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),

              const Gap(20),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: AppColors.kDarkOlive.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.kWarmTan, size: 24),
              const Gap(12),
              Text(
                title,
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.kDarkOlive),
              ),
            ],
          ),
          const Gap(20),
          ...children,
        ],
      ),
    );
  }
}
