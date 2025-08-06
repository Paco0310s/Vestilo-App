import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vestilo_app/models/files/svg_file.dart';

import 'asset_file.dart';
import 'local_file.dart';
import 'network_file.dart';

abstract class AdaptedFile {
  final Key? key; // Clave única opcional para identificar archivos

  AdaptedFile({this.key});

  /// Método abstracto para obtener un widget de representación
  Widget getWidget({BoxFit fit = BoxFit.cover, double? width, double? height});

  String getSourceDescription();

  static AssetFile asset(String assetPath) {
    return AssetFile(assetPath: assetPath);
  }

  static LocalFile local(String localPath) {
    return LocalFile(localPath: localPath);
  }

  static NetworkFile network(String url) {
    return NetworkFile(url: url);
  }

  static PickedFile picked(String path) {
    return PickedFile(path);
  }

  static SvgFile svg(String assetPath, {ColorFilter? colorFilter}) {
    return SvgFile(assetPath: assetPath, colorFilter: colorFilter);
  }

  static AdaptedFile from(AdaptedFile file) {
    return file;
  }
}
