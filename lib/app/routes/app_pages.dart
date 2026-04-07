import 'package:get/get.dart';

import '../modules/bill_history/bindings/bill_history_binding.dart';
import '../modules/bill_history/views/bill_history_view.dart';
import '../modules/billing/bindings/billing_binding.dart';
import '../modules/billing/views/billing_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/parties/bindings/parties_binding.dart';
import '../modules/parties/views/parties_view.dart';
import '../modules/quotation/bindings/quotation_binding.dart';
import '../modules/quotation/views/quotation_view.dart';
import '../modules/rojmel/bindings/rojmel_binding.dart';
import '../modules/rojmel/views/rojmel_view.dart';
import '../modules/stock/bindings/stock_binding.dart';
import '../modules/stock/views/stock_view.dart';
import '../modules/workers/bindings/workers_binding.dart';
import '../modules/workers/views/workers_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.HOME;

  static final routes = [
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.PARTIES,
      page: () => const PartiesView(),
      binding: PartiesBinding(),
    ),
    GetPage(
      name: _Paths.BILLING,
      page: () => const BillingView(),
      binding: BillingBinding(),
    ),
    GetPage(
      name: _Paths.ROJMEL,
      page: () => const RojmelView(),
      binding: RojmelBinding(),
    ),
    GetPage(
      name: _Paths.STOCK,
      page: () => const StockView(),
      binding: StockBinding(),
    ),
    GetPage(
      name: _Paths.WORKERS,
      page: () => const WorkersView(),
      binding: WorkersBinding(),
    ),
    GetPage(
      name: _Paths.QUOTATION,
      page: () => const QuotationView(),
      binding: QuotationBinding(),
    ),
    GetPage(
      name: _Paths.BILL_HISTORY,
      page: () => const BillHistoryView(),
      binding: BillHistoryBinding(),
    ),
  ];
}
