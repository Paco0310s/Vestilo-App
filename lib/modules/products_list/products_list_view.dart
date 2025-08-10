import 'package:flutter/material.dart';
import 'package:vestilo_app/router/routes.dart';
import 'package:vestilo_app/services/navigation_service.dart';

class ProductsListView extends StatelessWidget {
  const ProductsListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lista de Productos')),
      body: const Center(child: Text('Aquí va la lista de productos')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          NavigationService.replaceWith(context, Routes.productRegister);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
