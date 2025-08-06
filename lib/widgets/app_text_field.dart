import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

import 'app_text.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String text;
  final double fontSize;
  final Color? textColor;
  final FontWeight fontWeight;
  final String? hintText;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final bool obscureText;
  final void Function(String)? onChanged;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final AppTextFieldType type;

  const AppTextField({
    super.key,
    required this.text,
    this.hintText,
    this.controller,
    this.inputFormatters,
    this.keyboardType,
    this.obscureText = false,
    this.onChanged,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.type = AppTextFieldType.withoutBorder,
    this.fontSize = 14.0,
    this.textColor,
    this.fontWeight = FontWeight.normal,
  });

  @override
  Widget build(BuildContext context) {
    if (type == AppTextFieldType.withoutBorder) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppText(text, color: textColor, fontSize: fontSize, fontWeight: fontWeight),
          const Gap(10),
          TextFormField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hintText,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(width: 2)),
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
            ),
            cursorColor: textColor,
            validator: validator,
            inputFormatters: inputFormatters,
            keyboardType: keyboardType,
            obscureText: obscureText,
            onChanged: onChanged,
          ),
        ],
      );
    }

    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        // filled: true,
        // fillColor: AppColors.accent.withOpacity(0.1),
        labelText: text,
        floatingLabelStyle: const TextStyle(),

        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(width: 2)),
      ),
      cursorColor: textColor,
      validator: validator,
      inputFormatters: inputFormatters,
      keyboardType: keyboardType,
      obscureText: obscureText,
      onChanged: onChanged,
    );
  }
}

enum AppTextFieldType { withBorder, withoutBorder }
