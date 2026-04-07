import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/billing_controller.dart';
import '../../../data/models/party_model.dart';
import '../../../data/models/product_model.dart';

class BillingView extends GetView<BillingController> {
  const BillingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text('billing'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Get.toNamed('/bill-history'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildInvoiceHeader(),
            Expanded(
              child: _buildItemList(),
            ),
            _buildPremiumSummary(),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.indigo,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CUSTOMER DETAILS',
            style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
          const SizedBox(height: 8),
          Obx(() => Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.white24),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Party>(
                    isExpanded: true,
                    hint: const Text('Select Party', style: TextStyle(color: Colors.white)),
                    dropdownColor: Colors.indigo.shade800,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                    value: controller.selectedParty.value,
                    items: controller.parties
                        .map((p) => DropdownMenuItem(
                              value: p,
                              child: Text(p.name, style: const TextStyle(color: Colors.white)),
                            ))
                        .toList(),
                    onChanged: (val) => controller.selectedParty.value = val,
                  ),
                ),
              )),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildItemList() {
    return Obx(() {
      if (controller.billItems.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.receipt_long, size: 80, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              Text('No items added yet', style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
            ],
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.only(top: 16, bottom: 100),
        itemCount: controller.billItems.length,
        itemBuilder: (context, index) {
          final item = controller.billItems[index];
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${item.quantity} ${item.unit} x ₹${item.rate}',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${item.amount.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.indigo),
                  ),
                  GestureDetector(
                    onTap: () => controller.billItems.removeAt(index),
                    child: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 20),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildPremiumSummary() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal', style: TextStyle(color: Colors.grey.shade600)),
              Obx(() => Text('₹ ${controller.subTotal.value.toStringAsFixed(2)}')),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('GST (${controller.gstPercentage.value}%)', style: TextStyle(color: Colors.grey.shade600)),
              Obx(() => Text('₹ ${controller.gstAmount.value.toStringAsFixed(2)}', style: const TextStyle(color: Colors.orange))),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Grand Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
              Obx(() => Text(
                    '₹ ${controller.grandTotal.value.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.indigo),
                  )),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _showAddItemDialog,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Add Item'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo.shade50,
                    foregroundColor: Colors.indigo,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: controller.generateAndSharePDF,
                  icon: const Icon(Icons.share),
                  label: const Text('Share'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey.shade700,
                    side: BorderSide(color: Colors.grey.shade300),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: controller.saveBill,
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Save bill'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddItemDialog() {
    final qtyController = TextEditingController(text: '1');
    Rxn<Product> selectedProd = Rxn<Product>();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add Item to Bill', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Obx(() => DropdownButtonFormField<Product>(
                  decoration: InputDecoration(
                    labelText: 'Select Product',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    prefixIcon: const Icon(Icons.inventory_2),
                    // Show available stock as a helper text
                    helperText: selectedProd.value != null 
                      ? '${'available_stock'.tr}: ${selectedProd.value!.quantity} ${selectedProd.value!.unit}'
                      : 'select_product_first'.tr,
                    helperStyle: TextStyle(
                      color: selectedProd.value != null && selectedProd.value!.quantity <= 0 
                        ? Colors.red 
                        : Colors.indigo
                    ),
                  ),
                  items: controller.products.map((p) => DropdownMenuItem(
                    value: p, 
                    child: Text('${p.name} (Qty: ${p.quantity})')
                  )).toList(),
                  onChanged: (val) => selectedProd.value = val,
                )),
            const SizedBox(height: 16),
            TextField(
              controller: qtyController,
              decoration: InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                prefixIcon: const Icon(Icons.add_box),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (selectedProd.value != null) {
                    controller.addItem(selectedProd.value!, double.tryParse(qtyController.text) ?? 1.0);
                    Get.back();
                  } else {
                    Get.snackbar('Error', 'Please select a product');
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text('Add to List'),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

extension CardExtension on Card {
  Widget padding(EdgeInsets geometry) => Padding(padding: geometry, child: this);
}
