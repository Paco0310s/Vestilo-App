import 'package:flutter/material.dart';
import 'package:vestilo_app/models/files/adapted_file.dart';

class AssetFile extends AdaptedFile {
  final String assetPath; // Ruta del asset dentro del proyecto

  AssetFile({required this.assetPath, super.key});

  @override
  Widget getWidget({BoxFit fit = BoxFit.cover, double? width, double? height}) {
    return Image.asset(assetPath, fit: fit, width: width, height: height);
  }

  @override
  String getSourceDescription() => 'Asset File: $assetPath';
}
