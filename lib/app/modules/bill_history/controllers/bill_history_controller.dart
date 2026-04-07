import 'package:get/get.dart';
import '../../../data/models/bill_model.dart';
import '../../../data/models/party_model.dart';
import '../../../data/services/firestore_service.dart';

class BillHistoryController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  
  final bills = <Bill>[].obs;
  final parties = <Party>[].obs;
  
  final selectedParty = Rxn<Party>();
  final searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    bills.bindStream(_firestoreService.getBills());
    parties.bindStream(_firestoreService.getParties());
  }

  List<Bill> get filteredBills {
    return bills.where((bill) {
      final matchesParty = selectedParty.value == null || bill.partyId == selectedParty.value!.id;
      final matchesSearch = bill.billNumber.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
                          bill.partyName.toLowerCase().contains(searchQuery.value.toLowerCase());
      return matchesParty && matchesSearch;
    }).toList();
  }

  void clearFilters() {
    selectedParty.value = null;
    searchQuery.value = '';
  }
}
