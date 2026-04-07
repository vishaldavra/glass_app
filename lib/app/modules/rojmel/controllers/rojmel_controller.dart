import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/party_model.dart';
import '../../../data/services/firestore_service.dart';

class RojmelController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  
  final transactions = <TransactionModel>[].obs;
  final parties = <Party>[].obs;
  
  // Search and Filter
  final searchQuery = ''.obs;
  final selectedDate = Rxn<DateTime>(DateTime.now());
  final selectedPeriod = 'Day'.obs; // Day, Week, Month, Year, Custom
  final selectedDateRange = Rxn<DateTimeRange>();

  // Summary Totals
  final totalIn = 0.0.obs;
  final totalOut = 0.0.obs;
  final balance = 0.0.obs;

  // Selection for dialog
  final selectedParty = Rxn<Party>();
  final amountController = TextEditingController();
  final descController = TextEditingController();
  final selectedType = 'Payment In'.obs;
  final selectedEntryDate = DateTime.now().obs;

  @override
  void onInit() {
    super.onInit();
    transactions.bindStream(_firestoreService.getTransactions());
    parties.bindStream(_firestoreService.getParties());
    
    // update totals when filters change
    ever(transactions, (_) => _calculateTotals());
    ever(selectedDate, (_) => _calculateTotals());
    ever(selectedPeriod, (_) => _calculateTotals());
    ever(selectedDateRange, (_) => _calculateTotals());
  }

  void _calculateTotals() {
    double tin = 0;
    double tout = 0;
    
    final list = filteredTransactions;
    for (var tx in list) {
      if (tx.type == 'Payment In' || tx.type == 'Sales' || tx.type == 'Work Credit') {
        tin += tx.amount;
      } else {
        tout += tx.amount;
      }
    }
    
    totalIn.value = tin;
    totalOut.value = tout;
    balance.value = tin - tout;
  }

  List<TransactionModel> get filteredTransactions {
    return transactions.where((tx) {
      final matchesSearch = tx.partyName.toLowerCase().contains(searchQuery.value.toLowerCase());
      
      if (selectedDate.value == null && selectedDateRange.value == null) return matchesSearch;
      
      bool dateMatch = false;
      
      if (selectedPeriod.value == 'Custom' && selectedDateRange.value != null) {
        dateMatch = tx.date.isAfter(selectedDateRange.value!.start.subtract(const Duration(seconds: 1))) &&
                    tx.date.isBefore(selectedDateRange.value!.end.add(const Duration(days: 1)));
      } else {
        final now = selectedDate.value ?? DateTime.now();
        if (selectedPeriod.value == 'Day') {
          dateMatch = tx.date.year == now.year && tx.date.month == now.month && tx.date.day == now.day;
        } else if (selectedPeriod.value == 'Week') {
          final weekAgo = now.subtract(const Duration(days: 7));
          dateMatch = tx.date.isAfter(weekAgo) && tx.date.isBefore(now.add(const Duration(days: 1)));
        } else if (selectedPeriod.value == 'Month') {
          dateMatch = tx.date.year == now.year && tx.date.month == now.month;
        } else if (selectedPeriod.value == 'Year') {
          dateMatch = tx.date.year == now.year;
        }
      }
      
      return matchesSearch && dateMatch;
    }).toList();
  }

  Map<String, List<TransactionModel>> get groupedTransactions {
    final Map<String, List<TransactionModel>> groups = {};
    for (var tx in filteredTransactions) {
      final dateKey = DateFormat('yyyy-MM-dd').format(tx.date);
      if (!groups.containsKey(dateKey)) {
        groups[dateKey] = [];
      }
      groups[dateKey]!.add(tx);
    }
    return groups;
  }

  void addTransaction({String? type}) async {
    if (amountController.text.isEmpty || selectedParty.value == null) {
      Get.snackbar('Error', 'Please enter amount and select party');
      return;
    }
    
    final finalType = type ?? selectedType.value;
    final amount = double.tryParse(amountController.text) ?? 0.0;
    
    final newTransaction = TransactionModel(
      date: selectedEntryDate.value,
      partyId: selectedParty.value!.id!,
      partyName: selectedParty.value!.name,
      amount: amount,
      type: finalType,
      description: descController.text,
    );
    
    try {
      // 1. Add Transaction
      await _firestoreService.addTransaction(newTransaction);
      
      // 2. Adjust Party Balance
      // 'Payment In', 'Sales', 'Work Credit' increase what the party owes us (+)
      // 'Payment Out', 'Purchase' decrease what the party owes us (-)
      double balanceAdjustment = 0;
      if (finalType == 'Payment In') {
        balanceAdjustment = -amount; // They paid us, they owe less
      } else if (finalType == 'Sales' || finalType == 'Work Credit') {
        balanceAdjustment = amount; // We sold/worked, they owe more
      } else if (finalType == 'Payment Out' || finalType == 'Purchase') {
        balanceAdjustment = -amount; // We paid them or purchased, balance goes down
      }
      
      if (balanceAdjustment != 0) {
        await _firestoreService.updatePartyBalance(selectedParty.value!.id!, balanceAdjustment);
      }

      Get.snackbar('Success', 'Transaction added and balance updated');
      clearFields();
      if (Get.isDialogOpen!) Get.back();
    } catch (e) {
      Get.snackbar('Error', 'Failed to add transaction: $e');
    }
  }

  Future<void> generateAndShareReport() async {
    try {
      // Load Gujarati Font using PdfGoogleFonts for robustness
      final ttf = await PdfGoogleFonts.notoSansGujaratiRegular();

      final pdf = pw.Document();
      final list = filteredTransactions;
      final periodName = selectedPeriod.value.tr;
      final dateStr = DateFormat('dd MMM yyyy').format(selectedDate.value ?? DateTime.now());

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(base: ttf),
          build: (context) => [
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Record Report / રોજમેળ રિપોર્ટ', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, font: ttf)),
                  pw.Text(dateStr, style: pw.TextStyle(font: ttf)),
                ],
              ),
            ),
            pw.Paragraph(text: 'Period/સમયગાળો: $periodName', style: pw.TextStyle(font: ttf)),
            pw.Table.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf),
              cellStyle: pw.TextStyle(font: ttf),
              headers: ['Date/તારીખ', 'Party/પાર્ટી', 'Type/પ્રકાર', 'In/જમા', 'Out/ઉધાર'],
              data: list.map((tx) {
                final isCredit = tx.type == 'Payment In' || tx.type == 'Sales' || tx.type == 'Work Credit';
                return [
                  DateFormat('dd-MM HH:mm').format(tx.date),
                  tx.partyName,
                  tx.type.tr,
                  isCredit ? tx.amount.toString() : '-',
                  isCredit ? '-' : tx.amount.toString(),
                ];
              }).toList(),
            ),
            pw.SizedBox(height: 20),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.end,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('Total In / કુલ જમા: ${totalIn.value}', style: pw.TextStyle(font: ttf)),
                    pw.Text('Total Out / કુલ ઉધાર: ${totalOut.value}', style: pw.TextStyle(font: ttf)),
                    pw.Divider(),
                    pw.Text('Balance / બાકી: ${balance.value}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: ttf)),
                  ],
                ),
              ],
            ),
          ],
        ),
      );

      final filename = 'rojmel_report_${selectedPeriod.value.toLowerCase().replaceAll(' ', '_')}.pdf';
      await Printing.sharePdf(bytes: await pdf.save(), filename: filename);
    } catch (e, stack) {
      debugPrint('PDF Error: $e');
      debugPrint(stack.toString());
      Get.snackbar(
        'Error', 
        'Report generation failed: ${e.toString().split('\n').first}', 
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
    }
  }

  void clearFields() {
    amountController.clear();
    descController.clear();
    selectedParty.value = null;
    selectedEntryDate.value = DateTime.now();
  }

  @override
  void onClose() {
    amountController.dispose();
    descController.dispose();
    super.onClose();
  }
}
