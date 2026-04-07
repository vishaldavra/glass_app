import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/worker_model.dart';
import '../../../data/services/firestore_service.dart';

class WorkersController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  
  final workers = <WorkerModel>[].obs;
  
  final nameController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    workers.bindStream(_firestoreService.getWorkers());
  }

  void addWorker() async {
    if (nameController.text.isEmpty) return;
    
    final newWorker = WorkerModel(
      name: nameController.text,
      phone: phoneController.text,
    );
    
    await _firestoreService.addWorker(newWorker);
    clearFields();
    if (Get.isDialogOpen!) Get.back();
  }

  void deleteWorker(String id) async {
    await _firestoreService.deleteWorker(id);
  }

  void clearFields() {
    nameController.clear();
    phoneController.clear();
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    super.onClose();
  }
}
