import 'detection_service.dart';

class ParsedTransaction {
  final String title;
  final double amount;
  final bool isIncome;
  final String category;
  final String bank;
  final String? account;
  final double? balance;
  final String? rrn;

  ParsedTransaction({
    required this.title,
    required this.amount,
    required this.isIncome,
    required this.category,
    this.bank = 'Bank Account',
    this.account,
    this.balance,
    this.rrn,
  });
}

class ParserService {
  static final DetectionService _detectionService = DetectionService();

  static ParsedTransaction? parse(String rawText, {String? notificationTitle}) {
    final candidate = _detectionService.processNotification(
      notificationTitle ?? '',
      rawText,
    );

    if (candidate == null) return null;

    return ParsedTransaction(
      title: candidate.merchant,
      amount: candidate.amount,
      isIncome: candidate.isIncome,
      category: candidate.suggestedCategory,
      bank: candidate.bank,
      account: candidate.account,
      balance: candidate.balance,
      rrn: candidate.rrn,
    );
  }

  static void rememberUserCategory(String merchant, String category) {
    _detectionService.categoryService.rememberCategory(merchant, category);
  }
}
