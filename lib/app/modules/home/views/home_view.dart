import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text('app_name'.tr),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () {
              // Toggle Language Logic
              var locale = Get.locale?.languageCode == 'gu'
                  ? const Locale('en', 'US')
                  : const Locale('gu', 'IN');
              Get.updateLocale(locale);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Get.offAllNamed('/login'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatCards(),
              const SizedBox(height: 24),
              Text(
                'Quick Actions',
                style: Get.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildActionGrid(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCards() {
    return Row(
      children: [
        Expanded(
          child: Obx(() => _statCard(
            'total_balance'.tr,
            '₹ ${controller.totalBalance.value.toStringAsFixed(0)}',
            Colors.orange,
            Icons.account_balance_wallet,
          )),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Obx(() => _statCard(
            'sales'.tr,
            '₹ ${controller.todaysSales.value.toStringAsFixed(0)}',
            Colors.green,
            Icons.trending_up,
          )),
        ),
      ],
    );
  }

  Widget _statCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionGrid() {
    final actions = [
      {'title': 'billing'.tr, 'icon': Icons.file_present, 'color': Colors.blue},
      {'title': 'parties'.tr, 'icon': Icons.people, 'color': Colors.purple},
      {'title': 'stock'.tr, 'icon': Icons.inventory, 'color': Colors.teal},
      {'title': 'rojmel'.tr, 'icon': Icons.book, 'color': Colors.deepOrange},
      {'title': 'workers'.tr, 'icon': Icons.engineering, 'color': Colors.brown},
      {'title': 'quotation'.tr, 'icon': Icons.request_quote, 'color': Colors.indigo},
      {'title': 'Bill History', 'icon': Icons.history, 'color': Colors.blueGrey},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        return InkWell(
          onTap: () {
            if (action['title'] == 'parties'.tr) {
              Get.toNamed('/parties');
            } else if (action['title'] == 'billing'.tr) {
              Get.toNamed('/billing');
            } else if (action['title'] == 'rojmel'.tr) {
              Get.toNamed('/rojmel');
            } else if (action['title'] == 'stock'.tr) {
              Get.toNamed('/stock');
            } else if (action['title'] == 'workers'.tr) {
              Get.toNamed('/workers');
            } else if (action['title'] == 'quotation'.tr) {
              Get.toNamed('/quotation');
            } else if (action['title'] == 'Bill History') {
              Get.toNamed('/bill-history');
            } else {
              Get.snackbar('Processing', 'Opening ${action['title']}');
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  action['icon'] as IconData?,
                  color: action['color'] as Color,
                  size: 32,
                ),
                const SizedBox(height: 12),
                Text(
                  action['title'] as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
