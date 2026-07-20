import '../database/database_helper.dart';

class ExportService {
  static Future<String> generateCsv() async {
    final transactions = await DatabaseHelper.instance.getTransactions();
    final buffer = StringBuffer();

    // CSV Header
    buffer.writeln("ID,Title,Amount,Type,Date");

    for (final t in transactions) {
      final dateStr =
          "${t.date.year}-${t.date.month.toString().padLeft(2, '0')}-${t.date.day.toString().padLeft(2, '0')}";
      final type = t.isIncome ? "Credit" : "Debit";
      final title = t.title.replaceAll(',', ' ');
      buffer.writeln("${t.id},$title,${t.amount},$type,$dateStr");
    }

    return buffer.toString();
  }
}
