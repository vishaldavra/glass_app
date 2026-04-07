import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../../../data/models/bill_model.dart';
import '../../../data/models/party_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/services/firestore_service.dart';

class BillingController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  
  final parties = <Party>[].obs;
  final products = <Product>[].obs;
  
  final selectedParty = Rxn<Party>();
  final billItems = <BillItem>[].obs;
  
  final subTotal = 0.0.obs;
  final gstAmount = 0.0.obs;
  final grandTotal = 0.0.obs;
  final gstPercentage = 18.0.obs;

  @override
  void onInit() {
    super.onInit();
    parties.bindStream(_firestoreService.getParties());
    products.bindStream(_firestoreService.getProducts());
  }

  void addItem(Product product, double qty) {
    if (product.id == null) return;
    
    // Check if enough stock is available
    if (product.quantity < qty) {
      Get.snackbar(
        'insufficient_stock'.tr,
        '${'available_stock'.tr}: ${product.quantity} ${product.unit}',
        backgroundColor: Colors.orange[100],
        colorText: Colors.orange[900],
      );
      return;
    }

    final amount = product.rate * qty;
    billItems.add(BillItem(
      productId: product.id,
      name: product.name,
      quantity: qty,
      rate: product.rate,
      amount: amount,
      unit: product.unit,
    ));
    updateTotals();
  }

  void updateTotals() {
    subTotal.value = billItems.fold(0, (sum, item) => sum + item.amount);
    gstAmount.value = subTotal.value * (gstPercentage.value / 100);
    grandTotal.value = subTotal.value + gstAmount.value;
  }

  Future<void> generateAndSharePDF() async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Dharmanandan Glass - Invoice', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              pw.Text('Party: ${selectedParty.value?.name ?? 'N/A'}'),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                headers: ['Item', 'Qty', 'Rate', 'Total'],
                data: billItems.map((item) => [item.name, item.quantity.toString(), item.rate.toString(), item.amount.toString()]).toList(),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Sub Total: ₹ ${subTotal.value}'),
              pw.Text('GST (${gstPercentage.value}%): ₹ ${gstAmount.value}'),
              pw.Text('Grand Total: ₹ ${grandTotal.value}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ],
          );
        },
      ),
    );

    final bytes = await pdf.save();
    await Printing.sharePdf(bytes: bytes, filename: 'invoice.pdf');
  }

  void saveBill() async {
    if (selectedParty.value == null || billItems.isEmpty) {
      Get.snackbar('Error', 'Please select a party and add items');
      return;
    }
    
    try {
      final billId = 'INV-${DateTime.now().millisecondsSinceEpoch}';
      final bill = Bill(
        billNumber: billId,
        date: DateTime.now(),
        partyId: selectedParty.value!.id!,
        partyName: selectedParty.value!.name,
        items: List.from(billItems),
        subTotal: subTotal.value,
        gstPercentage: gstPercentage.value,
        gstAmount: gstAmount.value,
        grandTotal: grandTotal.value,
      );

      // 1. Final Stock Check
      for (var item in billItems) {
        if (item.productId != null) {
          final product = products.firstWhereOrNull((p) => p.id == item.productId);
          if (product == null || product.quantity < item.quantity) {
            Get.snackbar(
              'stock_error'.tr,
              '${item.name}: ${'available_stock'.tr} ${product?.quantity ?? 0}',
              backgroundColor: Colors.red[100],
              colorText: Colors.red[900],
            );
            return;
          }
        }
      }

      // 2. Save Bill
      await _firestoreService.addBill(bill);

      // 3. Update Stock for each item
      for (var item in billItems) {
        if (item.productId != null) {
          await _firestoreService.updateProductStock(item.productId!, -item.quantity);
        }
      }

      // 3. Update Party Balance
      await _firestoreService.updatePartyBalance(selectedParty.value!.id!, grandTotal.value);

      // 4. Add Transaction record (for Ledger/Rojmel)
      final transaction = TransactionModel(
        date: DateTime.now(),
        partyId: selectedParty.value!.id!,
        partyName: selectedParty.value!.name,
        description: 'Bill #$billId',
        amount: grandTotal.value,
        type: 'Sales', // Use 'Sales' to match model comment
      );
      await _firestoreService.addTransaction(transaction);

      Get.snackbar('Success', 'Bill #$billId saved and stock updated');
      clearBill();
    } catch (e) {
      debugPrint('Error saving bill: $e');
      Get.snackbar(
        'Error', 
        'Could not save bill. Please check if all items have a valid price and the party is selected.',
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
    }
  }

  void clearBill() {
    selectedParty.value = null;
    billItems.clear();
    updateTotals();
  }
}
