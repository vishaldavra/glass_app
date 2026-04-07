import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/quotation_controller.dart';

class QuotationView extends GetView<QuotationController> {
  const QuotationView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('quotation'.tr),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Obx(() => SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'Sq.ft', label: Text('Sq.ft')),
                      ButtonSegment(value: 'Rft', label: Text('Rft')),
                    ],
                    selected: {controller.calculationType.value},
                    onSelectionChanged: (set) => controller.calculationType.value = set.first,
                  )),
              const SizedBox(height: 24),
              TextField(
                controller: controller.heightController,
                decoration: const InputDecoration(labelText: 'Height (Inches/Rft)', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                onChanged: (_) => controller.calculate(),
              ),
              const SizedBox(height: 16),
              Obx(() => Visibility(
                    visible: controller.calculationType.value == 'Sq.ft',
                    child: TextField(
                      controller: controller.widthController,
                      decoration: const InputDecoration(labelText: 'Width (Inches)', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => controller.calculate(),
                    ),
                  )),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.rateController,
                      decoration: const InputDecoration(labelText: 'Rate (₹)', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => controller.calculate(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: controller.quantityController,
                      decoration: const InputDecoration(labelText: 'Qty', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => controller.calculate(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.indigo.shade100),
                ),
                child: Column(
                  children: [
                     Obx(() => Text(
                      'Result: ${controller.resultSqFt.value.toStringAsFixed(2)} ${controller.calculationType.value}',
                      style: const TextStyle(fontSize: 16, color: Colors.indigo),
                    )),
                    const SizedBox(height: 8),
                    Obx(() => Text(
                      '₹ ${controller.totalAmount.value.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.indigo),
                    )),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: controller.shareQuotation,
                icon: const Icon(Icons.share),
                label: const Text('Share Quotation PDF'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
