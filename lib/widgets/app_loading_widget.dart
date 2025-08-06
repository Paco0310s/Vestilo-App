import 'package:flutter/material.dart';

class AppLoadingWidget extends StatelessWidget {
  final Color? color;
  const AppLoadingWidget({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return Center(child: CircularProgressIndicator(color: color));
  }
}
