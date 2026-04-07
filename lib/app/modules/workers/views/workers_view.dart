import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/workers_controller.dart';

class WorkersView extends GetView<WorkersController> {
  const WorkersView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('workers'.tr),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.workers.isEmpty) {
          return const Center(child: Text('No workers found'));
        }
        return ListView.builder(
          itemCount: controller.workers.length,
          itemBuilder: (context, index) {
            final worker = controller.workers[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.brown.shade100,
                  foregroundColor: Colors.brown,
                  child: Text(worker.name[0].toUpperCase()),
                ),
                title: Text(worker.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(worker.phone ?? 'No phone'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '₹ ${worker.balance}',
                      style: TextStyle(
                        color: worker.balance >= 0 ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.grey),
                      onPressed: () {
                        Get.dialog(
                          AlertDialog(
                            title: const Text('Delete Worker'),
                            content: Text('Are you sure you want to delete ${worker.name}?'),
                            actions: [
                              TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
                              TextButton(
                                onPressed: () {
                                  controller.deleteWorker(worker.id!);
                                  Get.back();
                                },
                                child: const Text('Delete', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
                onTap: () {
                  // Navigate to Worker Detail / Pay history
                },
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddWorkerDialog,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        child: const Icon(Icons.person_add),
      ),
    );
  }

  void _showAddWorkerDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Add Worker'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller.nameController,
              decoration: const InputDecoration(labelText: 'Worker Name'),
            ),
            TextField(
              controller: controller.phoneController,
              decoration: const InputDecoration(labelText: 'Phone'),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
          ElevatedButton(
            onPressed: controller.addWorker,
            child: Text('save'.tr),
          ),
        ],
      ),
    );
  }
}
