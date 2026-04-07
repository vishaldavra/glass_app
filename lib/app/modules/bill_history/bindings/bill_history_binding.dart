import 'package:get/get.dart';
import '../controllers/bill_history_controller.dart';

class BillHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BillHistoryController>(
      () => BillHistoryController(),
    );
  }
}
