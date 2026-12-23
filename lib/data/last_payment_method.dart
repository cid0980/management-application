import 'package:shared_preferences/shared_preferences.dart';

import '../domain/sales/payment_methods.dart' show isFinanceMethod;

/// THE PAYMENT METHOD THIS PHONE USED LAST
///
/// A new bill, and a new repair's advance, start at the method the counter
/// used last time on this phone instead of always at Cash (owner,
/// 2026-12-14): a shop that takes most of its money by UPI no longer taps UPI
/// on every bill. Kept on the phone, not in the shop's settings: each
/// counter has its own habit.
///
/// Only Cash, UPI and Card are remembered. Split and the finance companies
/// are decided per deal and need more filled in (the amounts, the loan
/// number), so they are never where a new bill starts.
///
/// Read at the start of the app ([load]) so a form can ask for it at once;
/// until then, and in tests, it is Cash.
class LastPaymentMethod {
  LastPaymentMethod._();

  /// The bill form.
  static const sale = 'sale';

  /// The advance on a new repair, and one more advance taken on the repair
  /// page.
  static const advance = 'advance';

  /// Money taken on a repair when the phone is handed back, and a balance
  /// collected after it.
  static const repairPay = 'repair-pay';

  /// The finance company picked last on a bill: where Finance starts, so
  /// a shop that sells on IDFC is not put on Bajaj by itself. Kept apart
  /// from [sale], which never starts on a finance company.
  static const _financeCompany = 'finance-company';

  static const _remembered = ['Cash', 'UPI', 'Card'];
  static final Map<String, String> _last = {};
  static String _key(String form) => 'last-payment-method.$form';

  static Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      for (final form in [sale, advance, repairPay]) {
        final m = p.getString(_key(form));
        if (m != null && _remembered.contains(m)) _last[form] = m;
      }
      final company = p.getString(_key(_financeCompany));
      if (company != null && isFinanceMethod(company)) {
        _last[_financeCompany] = company;
      }
    } catch (_) {
      // No store (a test, a broken install): every form starts at Cash.
    }
  }

  /// Where [form] starts: the method it was last saved with, else Cash.
  static String of(String form) => _last[form] ?? 'Cash';

  /// After a save: [method] becomes where [form] starts next time, unless it
  /// is Split or a finance company.
  static Future<void> remember(String form, String method) async {
    if (!_remembered.contains(method)) return;
    _last[form] = method;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_key(form), method);
    } catch (_) {
      // Kept for this session only.
    }
  }

  /// The finance company a bill used last on this phone; null when none.
  static String? company() => _last[_financeCompany];

  /// After a financed bill: [company] is where Finance starts next time.
  static Future<void> rememberCompany(String company) async {
    if (!isFinanceMethod(company)) return;
    _last[_financeCompany] = company;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_key(_financeCompany), company);
    } catch (_) {
      // Kept for this session only.
    }
  }

  /// For tests: nothing remembered.
  static void reset() => _last.clear();
}
