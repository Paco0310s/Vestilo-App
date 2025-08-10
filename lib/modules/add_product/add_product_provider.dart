import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vestilo_app/models/product.dart';
import 'package:vestilo_app/services/image_compression_service.dart';
import 'package:vestilo_app/services/product_service.dart';
import 'package:vestilo_app/utils/app_logger.dart';

// Estado para el formulario de agregar producto
class AddProductState {
  final Product product;
  final bool isLoading;
  final String? error;
  final bool isValid;

  const AddProductState({required this.product, this.isLoading = false, this.error, this.isValid = false});

  AddProductState copyWith({Product? product, bool? isLoading, String? error, bool? isValid}) {
    return AddProductState(product: product ?? this.product, isLoading: isLoading ?? this.isLoading, error: error, isValid: isValid ?? this.isValid);
  }
}

// Notifier para manejar el estado del formulario
class AddProductNotifier extends Notifier<AddProductState> {
  @override
  AddProductState build() {
    return AddProductState(product: Product.empty());
  }

  void updateName(String name) {
    final updatedProduct = state.product.copyWith(name: name);
    state = state.copyWith(product: updatedProduct, isValid: _validateProduct(updatedProduct));
  }

  void updateDescription(String? description) {
    final updatedProduct = state.product.copyWith(description: description);
    state = state.copyWith(product: updatedProduct, isValid: _validateProduct(updatedProduct));
  }

  void updateColor(String color) {
    final updatedProduct = state.product.copyWith(color: color);
    state = state.copyWith(product: updatedProduct, isValid: _validateProduct(updatedProduct));
  }

  void updateSize(String? size) {
    final updatedProduct = state.product.copyWith(size: size);
    state = state.copyWith(product: updatedProduct, isValid: _validateProduct(updatedProduct));
  }

  void updatePurchasePrice(double purchasePrice) {
    final updatedProduct = state.product.copyWith(purchasePrice: purchasePrice);
    state = state.copyWith(product: updatedProduct, isValid: _validateProduct(updatedProduct));
  }

  void updateSalePrice(double salePrice) {
    final updatedProduct = state.product.copyWith(salePrice: salePrice);
    state = state.copyWith(product: updatedProduct, isValid: _validateProduct(updatedProduct));
  }

  void updateStatus(ProductStatus status) {
    final updatedProduct = state.product.copyWith(status: status);
    state = state.copyWith(product: updatedProduct, isValid: _validateProduct(updatedProduct));
  }

  Future<void> addImageFromSource(ImageSource source) async {
    try {
      AppLogger.info('📸 Seleccionando imagen desde: ${source.name}');

      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: source, maxWidth: 1920, maxHeight: 1920, imageQuality: 85);

      if (image != null) {
        AppLogger.info('✅ Imagen seleccionada: ${image.path}');

        // Comprimir la imagen antes de agregarla
        final File imageFile = File(image.path);
        final File? compressedImage = await ImageCompressionService.compressImage(imageFile);

        if (compressedImage != null) {
          // Agregar la imagen comprimida al estado
          final List<File> currentImages = List.from(state.product.images);
          currentImages.add(compressedImage);

          final updatedProduct = state.product.copyWith(images: currentImages);
          state = state.copyWith(product: updatedProduct, isValid: _validateProduct(updatedProduct));

          AppLogger.info('✅ Imagen comprimida y agregada. Total: ${currentImages.length}');
        } else {
          AppLogger.error('💥 Error al comprimir la imagen');
          state = state.copyWith(error: 'Error al comprimir la imagen');
        }
      }
    } catch (error) {
      AppLogger.error('💥 Error al agregar imagen: $error');
      state = state.copyWith(error: 'Error al agregar imagen');
    }
  }

  // Función legacy para mantener compatibilidad (usa galería por defecto)
  Future<void> addImage() async {
    await addImageFromSource(ImageSource.gallery);
  }

  void removeImage(int index) {
    if (index >= 0 && index < state.product.images.length) {
      final List<File> currentImages = List.from(state.product.images);
      currentImages.removeAt(index);

      final updatedProduct = state.product.copyWith(images: currentImages);
      state = state.copyWith(product: updatedProduct, isValid: _validateProduct(updatedProduct));
    }
  }

  Future<void> saveProduct() async {
    if (!state.isValid) {
      state = state.copyWith(error: 'Por favor completa todos los campos requeridos');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      AppLogger.info('💾 Guardando producto: ${state.product.name}');

      final result = await ProductService.createProduct(state.product);

      result.when(
        (failure) {
          AppLogger.error('💥 Error al guardar producto: ${failure.message}');
          state = state.copyWith(isLoading: false, error: 'Error al guardar el producto: ${failure.message}');
        },
        (product) {
          AppLogger.info('✅ Producto guardado exitosamente: ${product.name}');

          // Reset form después de guardar exitosamente
          state = AddProductState(product: Product.empty());
        },
      );
    } catch (error) {
      AppLogger.error('💥 Error inesperado al guardar producto: $error');
      state = state.copyWith(isLoading: false, error: 'Error inesperado al guardar el producto');
    }
  }

  void resetForm() {
    state = AddProductState(product: Product.empty());
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  bool _validateProduct(Product product) {
    return product.name.isNotEmpty && product.color.isNotEmpty && product.purchasePrice > 0 && product.salePrice > 0;
  }
}

// Provider para el notifier
final addProductProvider = NotifierProvider<AddProductNotifier, AddProductState>(() {
  return AddProductNotifier();
});
