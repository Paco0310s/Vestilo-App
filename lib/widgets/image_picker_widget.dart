import 'dart:io';
import 'package:flutter/material.dart';
import 'package:vestilo_app/widgets/app_colors.dart';

class ImagePickerWidget extends StatelessWidget {
  final List<File> images;
  final VoidCallback onAddImage;
  final Function(int) onRemoveImage;
  final int maxImages;

  const ImagePickerWidget({super.key, required this.images, required this.onAddImage, required this.onRemoveImage, this.maxImages = 5});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Imágenes del Producto',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.kDarkOlive),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.kCreamColor.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.kCoolGray.withOpacity(0.3), width: 1),
          ),
          child: Column(
            children: [
              // Grid de imágenes
              if (images.isNotEmpty)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1,
                  ),
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    return _ImageTile(image: images[index], onRemove: () => onRemoveImage(index));
                  },
                ),

              if (images.isNotEmpty) const SizedBox(height: 16),

              // Botón para agregar imagen
              if (images.length < maxImages)
                InkWell(
                  onTap: onAddImage,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 100,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.kWarmTan.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.kWarmTan, width: 2, style: BorderStyle.solid),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_photo_alternate_outlined, size: 32, color: AppColors.kWarmTan),
                        SizedBox(height: 8),
                        Text(
                          'Agregar Imagen',
                          style: TextStyle(color: AppColors.kWarmTan, fontWeight: FontWeight.w600),
                        ),
                        Text('Toca para seleccionar', style: TextStyle(color: AppColors.kWarmTan, fontSize: 12)),
                      ],
                    ),
                  ),
                ),

              // Texto informativo
              if (images.isEmpty) const Text('No hay imágenes agregadas', style: TextStyle(color: AppColors.kCoolGray, fontSize: 14)),

              if (images.length >= maxImages)
                Text(
                  'Máximo $maxImages imágenes permitidas',
                  style: const TextStyle(color: AppColors.kWarning, fontSize: 12, fontStyle: FontStyle.italic),
                ),

              if (images.isNotEmpty && images.length < maxImages)
                Text('${images.length}/$maxImages imágenes agregadas', style: const TextStyle(color: AppColors.kCoolGray, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ImageTile extends StatelessWidget {
  final File image;
  final VoidCallback onRemove;

  const _ImageTile({required this.image, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Imagen
            Image.file(
              image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: AppColors.kCoolGray.withOpacity(0.3),
                  child: const Icon(Icons.broken_image, color: AppColors.kCoolGray),
                );
              },
            ),

            // Overlay con botón de eliminar
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: AppColors.kError, shape: BoxShape.circle),
                  child: const Icon(Icons.close, color: AppColors.kWhite, size: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
