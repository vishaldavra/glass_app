import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/stock_controller.dart';

class StockView extends GetView<StockController> {
  const StockView({super.key});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('stock'.tr),
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Glass'),
              Tab(text: 'Aluminium'),
              Tab(text: 'Accessories'),
            ],
            labelColor: Colors.white,
            indicatorColor: Colors.white,
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              _buildStockList('Glass'),
              _buildStockList('Aluminium'),
              _buildStockList('Accessories'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _showAddProductDialog,
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildStockList(String category) {
    return Obx(() {
      final filtered = controller.products.where((p) => p.category == category).toList();
      if (filtered.isEmpty) {
        return const Center(child: Text('No items in this category'));
      }
      return ListView.builder(
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final prod = filtered[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: Text(prod.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Rate: ₹${prod.rate} / ${prod.unit}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: prod.quantity > 5 ? Colors.green.shade100 : Colors.red.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${prod.quantity} ${prod.unit}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: prod.quantity > 5 ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () {
                      Get.defaultDialog(
                        title: 'Delete Product',
                        middleText: 'Are you sure you want to delete ${prod.name}?',
                        textConfirm: 'Delete',
                        textCancel: 'Cancel',
                        confirmTextColor: Colors.white,
                        onConfirm: () {
                          controller.deleteProduct(prod.id!);
                          Get.back();
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  void _showAddProductDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Add Product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller.nameController,
                decoration: const InputDecoration(labelText: 'Product Name'),
              ),
              Obx(() => DropdownButtonFormField<String>(
                value: controller.selectedCategory.value,
                decoration: const InputDecoration(labelText: 'Category'),
                items: ['Glass', 'Aluminium', 'Accessories'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (val) => controller.selectedCategory.value = val!,
              )),
              Obx(() => DropdownButtonFormField<String>(
                value: controller.selectedUnit.value,
                decoration: const InputDecoration(labelText: 'Unit'),
                items: ['Sq.ft', 'Rft', 'Nos', 'Kg'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (val) => controller.selectedUnit.value = val!,
              )),
              TextField(
                controller: controller.rateController,
                decoration: const InputDecoration(labelText: 'Rate'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: controller.qtyController,
                decoration: const InputDecoration(labelText: 'Initial Quantity'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
          ElevatedButton(
            onPressed: controller.addProduct,
            child: Text('save'.tr),
          ),
        ],
      ),
    );
  }
}
