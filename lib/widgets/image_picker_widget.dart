import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vestilo_app/widgets/app_colors.dart';

class ImagePickerWidget extends StatelessWidget {
  final List<File> images;
  final Function(ImageSource) onAddImageFromSource;
  final Function(int) onRemoveImage;
  final int maxImages;

  const ImagePickerWidget({super.key, required this.images, required this.onAddImageFromSource, required this.onRemoveImage, this.maxImages = 5});

  void _showImageSourceDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.kWhite,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
          ),
          child: SafeArea(
            child: Wrap(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Handle indicator
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(color: AppColors.kCoolGray.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2)),
                      ),
                      const SizedBox(height: 20),

                      // Title
                      const Text(
                        'Seleccionar imagen desde:',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.kDarkOlive),
                      ),
                      const SizedBox(height: 24),

                      // Options
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Camera option
                          _ImageSourceOption(
                            icon: Icons.camera_alt_outlined,
                            label: 'Cámara',
                            onTap: () {
                              Navigator.of(context).pop();
                              onAddImageFromSource(ImageSource.camera);
                            },
                          ),

                          // Gallery option
                          _ImageSourceOption(
                            icon: Icons.photo_library_outlined,
                            label: 'Galería',
                            onTap: () {
                              Navigator.of(context).pop();
                              onAddImageFromSource(ImageSource.gallery);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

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
            color: AppColors.kCreamColor.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.kCoolGray.withValues(alpha: 0.3), width: 1),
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
                  onTap: () => _showImageSourceDialog(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 100,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.kWarmTan.withValues(alpha: 0.1),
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
                        Text('Cámara o Galería', style: TextStyle(color: AppColors.kWarmTan, fontSize: 12)),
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

class _ImageSourceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ImageSourceOption({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 120,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.kWarmTan.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.kWarmTan.withValues(alpha: 0.3), width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(color: AppColors.kWarmTan, shape: BoxShape.circle),
              child: Icon(icon, color: AppColors.kWhite, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.kDarkOlive),
            ),
          ],
        ),
      ),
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
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4, offset: const Offset(0, 2))],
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
                  color: AppColors.kCoolGray.withValues(alpha: 0.3),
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
