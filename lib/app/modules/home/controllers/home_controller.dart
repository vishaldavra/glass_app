import 'package:get/get.dart';
import '../../../data/services/firestore_service.dart';
import '../../../data/models/transaction_model.dart';

class HomeController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  
  final totalBalance = 0.0.obs;
  final todaysSales = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    _listenToStats();
  }

  void _listenToStats() {
    // Calculate total balance from all parties
    _firestoreService.getParties().listen((parties) {
      double total = 0.0;
      for (var p in parties) {
        total += p.balance;
      }
      totalBalance.value = total;
    });

    // Calculate today's sales
    _firestoreService.getTransactions().listen((transactions) {
      double sales = 0.0;
      DateTime now = DateTime.now();
      for (var t in transactions) {
        if (t.type == 'Sales' && 
            t.date.day == now.day && 
            t.date.month == now.month && 
            t.date.year == now.year) {
          sales += t.amount;
        }
      }
      todaysSales.value = sales;
    });
  }
}
