import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class QuotationController extends GetxController {
  final heightController = TextEditingController();
  final widthController = TextEditingController();
  final rateController = TextEditingController();
  final quantityController = TextEditingController(text: '1');
  
  final resultSqFt = 0.0.obs;
  final totalAmount = 0.0.obs;
  final calculationType = 'Sq.ft'.obs;

  void calculate() {
    double h = double.tryParse(heightController.text) ?? 0.0;
    double w = double.tryParse(widthController.text) ?? 0.0;
    double r = double.tryParse(rateController.text) ?? 0.0;
    double q = double.tryParse(quantityController.text) ?? 1.0;

    if (calculationType.value == 'Sq.ft') {
      resultSqFt.value = (h * w) / 144; // Assuming height/width in inches
      totalAmount.value = resultSqFt.value * r * q;
    } else {
      // Running Foot
      resultSqFt.value = h; // Height as Rft
      totalAmount.value = h * r * q;
    }
  }

  Future<void> shareQuotation() async {
    final pdf = pw.Document();
    pdf.addPage(pw.Page(build: (pw.Context context) {
      return pw.Column(
        children: [
          pw.Text('Quotation - Dharmanandan Glass', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 20),
          pw.Text('Type: ${calculationType.value}'),
          pw.Text('Size: ${heightController.text} x ${widthController.text}'),
          pw.Text('Quantity: ${quantityController.text}'),
          pw.Text('Rate: ${rateController.text}'),
          pw.Divider(),
          pw.Text('Total: ₹ ${totalAmount.value.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        ],
      );
    }));

    await Printing.sharePdf(bytes: await pdf.save(), filename: 'quotation.pdf');
  }

  @override
  void onClose() {
    heightController.dispose();
    widthController.dispose();
    rateController.dispose();
    quantityController.dispose();
    super.onClose();
  }
}
