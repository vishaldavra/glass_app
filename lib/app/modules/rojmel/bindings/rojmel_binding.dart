import 'package:get/get.dart';

import '../controllers/rojmel_controller.dart';

class RojmelBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RojmelController>(
      () => RojmelController(),
    );
  }
}
