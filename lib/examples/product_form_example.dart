import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vestilo_app/modules/add_product/add_product_view.dart';
import 'package:vestilo_app/widgets/app_colors.dart';

class ProductFormExample extends StatelessWidget {
  const ProductFormExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kCreamColor,
      appBar: AppBar(
        backgroundColor: AppColors.kWarmTan,
        foregroundColor: AppColors.kWhite,
        title: Text('Ejemplo - Formulario de Productos', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ícono principal
              Container(
                padding: const EdgeInsets.all(32),
                decoration: const BoxDecoration(color: AppColors.kWarmTan, shape: BoxShape.circle),
                child: const Icon(Icons.inventory_2_outlined, size: 80, color: AppColors.kWhite),
              ),

              const SizedBox(height: 32),

              // Título
              Text(
                'Formulario Actualizado',
                style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.kDarkOlive),
              ),

              const SizedBox(height: 16),

              // Descripción
              Text(
                'Mejoras implementadas según tu solicitud',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 18, color: AppColors.kCoolGray),
              ),

              const SizedBox(height: 40),

              // Características
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.kWhite,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: AppColors.kDarkOlive.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Column(
                  children: [
                    _FeatureItem(icon: Icons.close, text: 'Método de pago removido', color: AppColors.kError),
                    const SizedBox(height: 16),
                    _FeatureItem(icon: Icons.camera_alt_outlined, text: 'Opción cámara o galería', color: AppColors.kSuccess),
                    const SizedBox(height: 16),
                    _FeatureItem(icon: Icons.photo_library_outlined, text: 'Selección intuitiva de fuente', color: AppColors.kInfo),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Botón para abrir formulario
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AddProductView()));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.kWarmTan,
                    foregroundColor: AppColors.kWhite,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                  ),
                  icon: const Icon(Icons.launch, size: 24),
                  label: Text('Probar Formulario', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _FeatureItem({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(fontSize: 16, color: AppColors.kDarkOlive, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}
