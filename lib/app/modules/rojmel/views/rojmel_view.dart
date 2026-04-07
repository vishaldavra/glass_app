import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/rojmel_controller.dart';
import '../../../data/models/party_model.dart';
import '../../../data/models/transaction_model.dart';

class RojmelView extends GetView<RojmelController> {
  const RojmelView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('rojmel'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo[700],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          _buildCalendarMenu(context),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildPremiumSummaryCard(),
            _buildSearchBar(),
            Expanded(child: _buildTransactionList()),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(child: _buildBottomActions()),
    );
  }

  Widget _buildCalendarMenu(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.calendar_month_outlined),
      tooltip: 'Select Period',
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      onSelected: (value) async {
        if (value == 'Custom') {
          final picked = await showDateRangePicker(
            context: context,
            firstDate: DateTime(2020),
            lastDate: DateTime(2100),
            initialDateRange: controller.selectedDateRange.value,
            builder: (context, child) => Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.light(primary: Colors.indigo[700]!),
              ),
              child: child!,
            ),
          );
          if (picked != null) {
            controller.selectedPeriod.value = 'Custom';
            controller.selectedDateRange.value = picked;
          }
        } else if (value == 'Report') {
          controller.generateAndShareReport();
        } else {
          controller.selectedPeriod.value = value;
          controller.selectedDate.value = DateTime.now();
        }
      },
      itemBuilder: (context) => [
        _buildPopupItem('Day', Icons.today, 'Today'.tr),
        _buildPopupItem('Week', Icons.date_range, 'This Week'.tr),
        _buildPopupItem('Month', Icons.calendar_view_month, 'This Month'.tr),
        _buildPopupItem('Custom', Icons.edit_calendar, 'Select Range'.tr),
        const PopupMenuDivider(),
        _buildPopupItem('Report', Icons.picture_as_pdf, 'Share Report'.tr),
      ],
    );
  }

  PopupMenuItem<String> _buildPopupItem(String value, IconData icon, String label) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.indigo),
          const SizedBox(width: 12),
          Text(label),
        ],
      ),
    );
  }

  Widget _buildPremiumSummaryCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.indigo[700],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Obx(() => Text(
                    _getSelectedPeriodTitle(),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.indigo[300]),
                  )),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildModernSummaryItem('you_got', controller.totalIn, Colors.green),
                      Container(height: 40, width: 1, color: Colors.grey[200]),
                      _buildModernSummaryItem('you_gave', controller.totalOut, Colors.red),
                      Container(height: 40, width: 1, color: Colors.grey[200]),
                      _buildModernSummaryItem('balance', controller.balance, Colors.blue[700]!),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getSelectedPeriodTitle() {
    if (controller.selectedPeriod.value == 'Custom' && controller.selectedDateRange.value != null) {
      final range = controller.selectedDateRange.value!;
      return '${DateFormat('dd MMM').format(range.start)} - ${DateFormat('dd MMM yyyy').format(range.end)}';
    }
    return '${controller.selectedPeriod.value.tr}: ${DateFormat('dd MMM yyyy').format(controller.selectedDate.value ?? DateTime.now())}';
  }

  Widget _buildModernSummaryItem(String label, RxDouble amount, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(label.tr, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
          const SizedBox(height: 6),
          Obx(() => Text(
            '₹${NumberFormat('#,##,###').format(amount.value)}',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: color),
          )),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: TextField(
        onChanged: (val) => controller.searchQuery.value = val,
        decoration: InputDecoration(
          hintText: 'search_party'.tr,
          prefixIcon: Icon(Icons.search, color: Colors.indigo[200]),
          contentPadding: const EdgeInsets.all(0),
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionList() {
    return Obx(() {
      final groups = controller.groupedTransactions;
      if (groups.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.auto_stories_outlined, size: 80, color: Colors.grey[100]),
              const SizedBox(height: 16),
              Text('no_tx_found'.tr, style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w500)),
            ],
          ),
        );
      }

      final dateKeys = groups.keys.toList()..sort((a, b) => b.compareTo(a));

      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: dateKeys.length,
        itemBuilder: (context, groupIndex) {
          final dateKey = dateKeys[groupIndex];
          final txs = groups[dateKey]!;
          final displayDate = _getDisplayDate(dateKey);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 20, 8, 12),
                child: Text(displayDate, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.grey[400])),
              ),
              ...txs.map((tx) => _buildTransactionCard(tx)),
            ],
          );
        },
      );
    });
  }

  String _getDisplayDate(String dateKey) {
    final date = DateTime.parse(dateKey);
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) return 'Today'.tr;
    final yesterday = now.subtract(const Duration(days: 1));
    if (date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day) return 'Yesterday'.tr;
    return DateFormat('EEEE, dd MMM yyyy').format(date);
  }

  Widget _buildTransactionCard(TransactionModel tx) {
    final isCredit = tx.type == 'Payment In' || tx.type == 'Sales' || tx.type == 'Work Credit';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Text(tx.partyName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(DateFormat('hh:mm a').format(tx.date), style: TextStyle(fontSize: 12, color: Colors.grey[400])),
            if (tx.description != null && tx.description!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(tx.description!, style: TextStyle(fontSize: 12, color: Colors.indigo[200], fontStyle: FontStyle.italic)),
              ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '₹${NumberFormat('#,##,###').format(tx.amount)}',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: isCredit ? Colors.green[600] : Colors.red[600]),
            ),
            Text(_getTranslatedType(tx.type), style: TextStyle(fontSize: 10, color: Colors.grey[300])),
          ],
        ),
      ),
    );
  }

  String _getTranslatedType(String type) {
    switch (type) {
      case 'Payment In': return 'payment_in'.tr;
      case 'Payment Out': return 'payment_out'.tr;
      case 'Sales': return 'sales'.tr;
      case 'Purchase': return 'purchase'.tr;
      case 'Work Credit': return 'work_credit'.tr;
      default: return type;
    }
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton('you_gave', Colors.red, () => _showAddEntryDialog('Payment Out')),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildActionButton('you_got', Colors.green, () => _showAddEntryDialog('Payment In')),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, Color color, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.1),
        foregroundColor: color,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(label.tr, style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
    );
  }

  void _showAddEntryDialog(String initialType) {
    controller.selectedType.value = initialType;
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(initialType == 'Payment In' ? 'add_got_entry'.tr : 'add_gave_entry'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(() => Container(
                decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: const Icon(Icons.event, color: Colors.indigo),
                  title: Text('date'.tr, style: const TextStyle(fontSize: 12)),
                  subtitle: Text(DateFormat('EEEE, dd MMM yyyy').format(controller.selectedEntryDate.value), style: const TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: Get.context!,
                      initialDate: controller.selectedEntryDate.value,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      final now = DateTime.now();
                      controller.selectedEntryDate.value = DateTime(picked.year, picked.month, picked.day, now.hour, now.minute);
                    }
                  },
                ),
              )),
              const SizedBox(height: 20),
              Obx(() => DropdownButtonFormField<Party>(
                decoration: InputDecoration(
                  labelText: 'select_party'.tr,
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
                items: controller.parties.map((p) => DropdownMenuItem(value: p, child: Text(p.name))).toList(),
                onChanged: (val) => controller.selectedParty.value = val,
              )),
              const SizedBox(height: 16),
              TextField(
                controller: controller.amountController,
                decoration: InputDecoration(
                  labelText: 'amount'.tr,
                  prefixText: '₹ ',
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
                keyboardType: TextInputType.number,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller.descController,
                decoration: InputDecoration(
                  labelText: 'remarks'.tr,
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 16),
              Obx(() => DropdownButtonFormField<String>(
                value: controller.selectedType.value,
                decoration: InputDecoration(
                  labelText: 'entry_type'.tr,
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
                items: (initialType == 'Payment In' 
                    ? ['Payment In', 'Sales', 'Work Credit'] 
                    : ['Payment Out', 'Purchase'])
                    .map((s) => DropdownMenuItem(value: s, child: Text(_getTranslatedType(s)))).toList(),
                onChanged: (val) => controller.selectedType.value = val!,
              )),
            ],
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(0, 0, 20, 20),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr, style: TextStyle(color: Colors.grey[400]))),
          ElevatedButton(
            onPressed: () => controller.addTransaction(),
            style: ElevatedButton.styleFrom(
              backgroundColor: initialType == 'Payment In' ? Colors.green : Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text('save'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
