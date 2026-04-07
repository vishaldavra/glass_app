import 'package:get/get.dart';

import '../controllers/workers_controller.dart';

class WorkersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WorkersController>(
      () => WorkersController(),
    );
  }
}
