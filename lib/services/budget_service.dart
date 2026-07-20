import '../database/database_helper.dart';
import 'notification_service.dart';

class BudgetService {
  static const String _budgetKey = 'monthly_budget_limit';

  static Future<void> setMonthlyBudget(double limit) async {
    await DatabaseHelper.instance.setSetting(_budgetKey, limit.toString());
    await checkAndSendBudgetWarningNotification();
  }

  static Future<double> getMonthlyBudget() async {
    final val = await DatabaseHelper.instance.getSetting(_budgetKey);
    if (val != null) {
      return double.tryParse(val) ?? 0.0;
    }
    return 0.0; // Default: 0 (No limit set)
  }

  static Future<double> getMonthlySpend() async {
    final transactions = await DatabaseHelper.instance.getTransactions();
    final now = DateTime.now();
    double totalSpend = 0;

    for (final t in transactions) {
      if (!t.isIncome &&
          t.date.month == now.month &&
          t.date.year == now.year) {
        totalSpend += t.amount;
      }
    }
    return totalSpend;
  }

  static Future<void> checkAndSendBudgetWarningNotification() async {
    final budget = await getMonthlyBudget();
    if (budget <= 0) return; // No budget limit configured

    final spend = await getMonthlySpend();

    final spendStr = spend.toStringAsFixed(
        spend.truncateToDouble() == spend ? 0 : 2);
    final budgetStr = budget.toStringAsFixed(
        budget.truncateToDouble() == budget ? 0 : 2);

    if (spend > budget) {
      final percentage = ((spend / budget) * 100).toInt();
      final overBy = (spend - budget).toStringAsFixed(
          (spend - budget).truncateToDouble() == (spend - budget) ? 0 : 2);

      await NotificationService.showBudgetWarningNotification(
        title: '🚨 Monthly Budget Exceeded!',
        body: 'You spent ₹$spendStr of ₹$budgetStr limit ($percentage%). Exceeded by ₹$overBy!',
      );
    } else if (spend >= budget * 0.9) {
      final percentage = ((spend / budget) * 100).toInt();
      await NotificationService.showBudgetWarningNotification(
        title: '⚠️ Monthly Budget Warning ($percentage%)',
        body: 'You have used $percentage% of your budget (₹$spendStr / ₹$budgetStr).',
      );
    }
  }
}
