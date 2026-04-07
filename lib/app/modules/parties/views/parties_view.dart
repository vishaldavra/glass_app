import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/parties_controller.dart';

class PartiesView extends GetView<PartiesController> {
  const PartiesView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('parties'.tr),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.parties.isEmpty) {
            return const Center(child: Text('No parties found'));
          }
          return ListView.builder(
            itemCount: controller.parties.length,
            itemBuilder: (context, index) {
              final party = controller.parties[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo.shade100,
                    foregroundColor: Colors.indigo,
                    child: Text(party.name[0].toUpperCase()),
                  ),
                  title: Text(party.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(party.phone ?? 'No phone'),
                  trailing: Text(
                    '₹ ${party.balance}',
                    style: TextStyle(
                      color: party.balance >= 0 ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () {
                    // Navigate to Party Ledger
                  },
                ),
              );
            },
          );
        }),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddPartyDialog,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddPartyDialog() {
    Get.dialog(
      AlertDialog(
        title: Text('add_new'.tr),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller.nameController,
                decoration: InputDecoration(labelText: 'party_name'.tr),
              ),
              TextField(
                controller: controller.phoneController,
                decoration: const InputDecoration(labelText: 'Phone'),
                keyboardType: TextInputType.phone,
              ),
              TextField(
                controller: controller.addressController,
                decoration: const InputDecoration(labelText: 'Address'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr),
          ),
          ElevatedButton(
            onPressed: controller.addParty,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
            child: Text('save'.tr),
          ),
        ],
      ),
    );
  }
}
