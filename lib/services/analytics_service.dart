import '../models/transaction_model.dart';

class AnalyticsService {
  static double totalIncome(List<TransactionModel> list) {
    return list.where((t) => t.isIncome).fold(0.0, (sum, t) => sum + t.amount);
  }

  static double totalExpense(List<TransactionModel> list) {
    return list.where((t) => !t.isIncome).fold(0.0, (sum, t) => sum + t.amount);
  }

  static Map<String, double> expenseByCategory(List<TransactionModel> list) {
    final Map<String, double> result = {};

    for (final t in list) {
      if (t.isIncome) continue;

      result[t.category] = (result[t.category] ?? 0) + t.amount;
    }

    return result;
  }
}
