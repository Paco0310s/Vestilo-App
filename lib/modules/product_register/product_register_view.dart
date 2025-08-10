import 'package:flutter/material.dart';

class ProductRegisterView extends StatelessWidget {
  const ProductRegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Producto')),
      body: const Center(child: Text('Aquí va el formulario de registro de productos')),
    );
  }
}
