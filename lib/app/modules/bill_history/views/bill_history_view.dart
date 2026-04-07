import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/bill_history_controller.dart';
import '../../../data/models/party_model.dart';

class BillHistoryView extends GetView<BillHistoryController> {
  const BillHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Invoice History', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: _buildBillList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.indigo,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by bill number or party...',
                border: InputBorder.none,
                icon: Icon(Icons.search, color: Colors.indigo),
              ),
              onChanged: (val) => controller.searchQuery.value = val,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Obx(() => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<Party>(
                          isExpanded: true,
                          hint: const Text('Filter by Party', style: TextStyle(color: Colors.white70)),
                          dropdownColor: Colors.indigo.shade800,
                          icon: const Icon(Icons.filter_list, color: Colors.white),
                          value: controller.selectedParty.value,
                          items: controller.parties
                              .map((p) => DropdownMenuItem(value: p, child: Text(p.name, style: const TextStyle(color: Colors.white))))
                              .toList(),
                          onChanged: (val) => controller.selectedParty.value = val,
                        ),
                      ),
                    )),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.clear_all, color: Colors.white),
                onPressed: controller.clearFilters,
                tooltip: 'Clear Filters',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBillList() {
    return Obx(() {
      final list = controller.filteredBills;
      if (list.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inventory_sharp, size: 64, color: Colors.grey.shade300),
              const SizedBox(height: 12),
              Text('No bills found', style: TextStyle(color: Colors.grey.shade500)),
            ],
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final bill = list[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(bill.billNumber, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
                  Text(
                    '₹ ${bill.grandTotal.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green),
                  ),
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(bill.partyName, style: const TextStyle(fontSize: 16, color: Colors.black87)),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('dd MMM yyyy, hh:mm a').format(bill.date),
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
              onTap: () {
                // Future: Open Bill PDF or Details
                Get.snackbar('Options', 'Feature to re-print or view details for Bill ${bill.billNumber} is coming soon!');
              },
            ),
          );
        },
      );
    });
  }
}
