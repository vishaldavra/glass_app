import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/product_model.dart';
import '../../../data/services/firestore_service.dart';

class StockController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  
  final products = <Product>[].obs;
  
  final nameController = TextEditingController();
  final rateController = TextEditingController();
  final qtyController = TextEditingController();
  final selectedCategory = 'Glass'.obs;
  final selectedUnit = 'Sq.ft'.obs;

  @override
  void onInit() {
    super.onInit();
    products.bindStream(_firestoreService.getProducts());
  }

  void addProduct() async {
    if (nameController.text.isEmpty) return;
    
    final newProduct = Product(
      name: nameController.text,
      category: selectedCategory.value,
      unit: selectedUnit.value,
      rate: double.tryParse(rateController.text) ?? 0.0,
      quantity: double.tryParse(qtyController.text) ?? 0.0,
    );
    
    await _firestoreService.addProduct(newProduct);
    clearFields();
    Get.back();
    Get.snackbar('Success', 'Product added successfully');
  }

  void deleteProduct(String id) async {
    await _firestoreService.deleteProduct(id);
    Get.snackbar('Deleted', 'Product removed from stock');
  }

  void clearFields() {
    nameController.clear();
    rateController.clear();
    qtyController.clear();
  }

  @override
  void onClose() {
    nameController.dispose();
    rateController.dispose();
    qtyController.dispose();
    super.onClose();
  }
}
