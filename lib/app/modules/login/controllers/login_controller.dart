import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';

class LoginController extends GetxController {
  final passwordController = TextEditingController();

  void login() {
    if (passwordController.text == "1234") { // Simple admin password as requested
      Get.offAllNamed(Routes.HOME);
    } else {
      Get.snackbar(
        'Error',
        'Invalid Password',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red,
      );
    }
  }

  @override
  void onClose() {
    passwordController.dispose();
    super.onClose();
  }
}
