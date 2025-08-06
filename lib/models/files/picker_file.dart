import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vestilo_app/models/files/adapted_file.dart';

class PickerFile extends AdaptedFile {
  final XFile xFile;

  PickerFile({required this.xFile, super.key});

  @override
  Widget getWidget({BoxFit fit = BoxFit.cover, double? width, double? height}) {
    return Image.file(File(xFile.path), fit: fit, width: width, height: height);
  }

  @override
  String getSourceDescription() => 'Picker File: ${xFile.path}';
}
