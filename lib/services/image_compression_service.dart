import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:vestilo_app/utils/app_logger.dart';

class ImageCompressionService {
  static const int maxWidth = 1024;
  static const int maxHeight = 1024;
  static const int quality = 85;
  static const int maxFileSizeKB = 500; // 500KB máximo

  /// Comprime una imagen y la guarda en el directorio temporal
  static Future<File?> compressImage(File imageFile) async {
    try {
      AppLogger.info('🖼️ Iniciando compresión de imagen: ${imageFile.path}');

      // Verificar si el archivo existe
      if (!await imageFile.exists()) {
        AppLogger.error('❌ El archivo de imagen no existe');
        return null;
      }

      // Obtener información del archivo original
      final int originalSize = await imageFile.length();
      AppLogger.info('📏 Tamaño original: ${(originalSize / 1024).toStringAsFixed(2)} KB');

      // Si la imagen ya es pequeña, no comprimirla
      if (originalSize <= maxFileSizeKB * 1024) {
        AppLogger.info('✅ Imagen ya es suficientemente pequeña, no se comprime');
        return imageFile;
      }

      // Obtener directorio temporal
      final Directory tempDir = await getTemporaryDirectory();
      final String fileName = 'compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String targetPath = '${tempDir.path}/$fileName';

      // Comprimir imagen
      final XFile? compressedImage = await FlutterImageCompress.compressAndGetFile(
        imageFile.absolute.path,
        targetPath,
        quality: quality,
        minWidth: 300,
        minHeight: 300,
        format: CompressFormat.jpeg,
        keepExif: false, // Remover metadatos para reducir tamaño
      );

      if (compressedImage == null) {
        AppLogger.error('❌ Error al comprimir la imagen');
        return null;
      }

      final File compressedFile = File(compressedImage.path);
      final int compressedSize = await compressedFile.length();
      final double compressionRatio = ((originalSize - compressedSize) / originalSize) * 100;

      AppLogger.info('✅ Imagen comprimida exitosamente:');
      AppLogger.info('   📏 Tamaño final: ${(compressedSize / 1024).toStringAsFixed(2)} KB');
      AppLogger.info('   📉 Reducción: ${compressionRatio.toStringAsFixed(1)}%');

      return compressedFile;
    } catch (error) {
      AppLogger.error('💥 Error al comprimir imagen: $error');
      return null;
    }
  }

  /// Comprime múltiples imágenes en paralelo
  static Future<List<File>> compressImages(List<File> imageFiles) async {
    AppLogger.info('🖼️ Comprimiendo ${imageFiles.length} imágenes...');

    final List<Future<File?>> compressionTasks = imageFiles.map((file) => compressImage(file)).toList();

    final List<File?> results = await Future.wait(compressionTasks);

    // Filtrar resultados nulos
    final List<File> compressedImages = results.where((file) => file != null).cast<File>().toList();

    AppLogger.info('✅ ${compressedImages.length}/${imageFiles.length} imágenes comprimidas exitosamente');

    return compressedImages;
  }

  /// Convierte una imagen a bytes comprimidos
  static Future<Uint8List?> compressImageToBytes(File imageFile) async {
    try {
      final File? compressedFile = await compressImage(imageFile);
      if (compressedFile == null) return null;

      final Uint8List bytes = await compressedFile.readAsBytes();

      // Limpiar archivo temporal si es diferente al original
      if (compressedFile.path != imageFile.path) {
        await compressedFile.delete();
      }

      return bytes;
    } catch (error) {
      AppLogger.error('💥 Error al convertir imagen a bytes: $error');
      return null;
    }
  }

  /// Obtiene información de una imagen sin comprimirla
  static Future<Map<String, dynamic>?> getImageInfo(File imageFile) async {
    try {
      final int size = await imageFile.length();
      final String extension = imageFile.path.split('.').last.toLowerCase();

      return {
        'path': imageFile.path,
        'size': size,
        'sizeKB': (size / 1024).toStringAsFixed(2),
        'extension': extension,
        'needsCompression': size > maxFileSizeKB * 1024,
      };
    } catch (error) {
      AppLogger.error('💥 Error al obtener información de imagen: $error');
      return null;
    }
  }

  /// Limpia archivos temporales de compresión
  static Future<void> cleanupTempFiles() async {
    try {
      final Directory tempDir = await getTemporaryDirectory();
      final List<FileSystemEntity> files = tempDir.listSync();

      int deletedCount = 0;
      for (final FileSystemEntity file in files) {
        if (file is File && file.path.contains('compressed_')) {
          await file.delete();
          deletedCount++;
        }
      }

      if (deletedCount > 0) {
        AppLogger.info('🧹 Limpiados $deletedCount archivos temporales de compresión');
      }
    } catch (error) {
      AppLogger.error('💥 Error al limpiar archivos temporales: $error');
    }
  }
}
