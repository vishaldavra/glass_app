import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/party_model.dart';
import '../../../data/services/firestore_service.dart';

class PartiesController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  final parties = <Party>[].obs;
  
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    parties.bindStream(_firestoreService.getParties());
  }

  void addParty() async {
    if (nameController.text.trim().isEmpty) return;
    
    final newParty = Party(
      name: nameController.text.trim(),
      phone: phoneController.text.trim(),
      address: addressController.text.trim(),
    );
    
    await _firestoreService.addParty(newParty);
    clearFields();
    Get.back(); // Close dialog
  }

  void clearFields() {
    nameController.clear();
    phoneController.clear();
    addressController.clear();
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.onClose();
  }
}
