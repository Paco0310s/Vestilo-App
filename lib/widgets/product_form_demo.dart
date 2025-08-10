import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vestilo_app/modules/add_product/add_product_view.dart';
import 'package:vestilo_app/widgets/app_colors.dart';

class ProductFormDemo extends StatelessWidget {
  const ProductFormDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kCreamColor,
      appBar: AppBar(
        backgroundColor: AppColors.kWarmTan,
        foregroundColor: AppColors.kWhite,
        title: Text('Demo - Formulario de Productos', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ícono
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(color: AppColors.kWarmTan, shape: BoxShape.circle),
                child: const Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.kWhite),
              ),

              const SizedBox(height: 24),

              // Título
              Text(
                'Formulario de Productos',
                style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.kDarkOlive),
              ),

              const SizedBox(height: 12),

              // Descripción
              Text(
                'Diseño bonito y funcional para agregar nuevos productos al inventario',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 16, color: AppColors.kCoolGray),
              ),

              const SizedBox(height: 40),

              // Botón para abrir el formulario
              SizedBox(
                width: double.infinity,
                height: 56,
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
                  icon: const Icon(Icons.add_circle_outline, size: 24),
                  label: Text('Abrir Formulario', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
              ),

              const SizedBox(height: 32),

              // Información de características
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.kWhite,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: AppColors.kDarkOlive.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Características del formulario:',
                      style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.kDarkOlive),
                    ),
                    const SizedBox(height: 12),
                    _FeatureItem(icon: Icons.palette_outlined, text: 'Diseño moderno y atractivo'),
                    _FeatureItem(icon: Icons.photo_camera_outlined, text: 'Selector de múltiples imágenes'),
                    _FeatureItem(icon: Icons.check_circle_outline, text: 'Validación en tiempo real'),
                    _FeatureItem(icon: Icons.devices_outlined, text: 'Completamente responsivo'),
                  ],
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

  const _FeatureItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.kWarmTan),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: GoogleFonts.poppins(fontSize: 14, color: AppColors.kCoolGray)),
          ),
        ],
      ),
    );
  }
}
