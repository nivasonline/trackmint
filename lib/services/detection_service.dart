import '../parser/bank_parser.dart';
import '../parser/parser_engine.dart';
import 'category_suggestion_service.dart';

class TransactionCandidate {
  final String id;
  final double amount;
  final String merchant;
  final String bank;
  final bool isIncome;
  final DateTime timestamp;
  final String rawText;
  final String suggestedCategory;
  final String? account;
  final double? balance;
  final String? rrn;

  TransactionCandidate({
    required this.id,
    required this.amount,
    required this.merchant,
    required this.bank,
    required this.isIncome,
    required this.timestamp,
    required this.rawText,
    required this.suggestedCategory,
    this.account,
    this.balance,
    this.rrn,
  });
}

class DetectionService {
  final ParserEngine _parserEngine = ParserEngine();
  final CategorySuggestionService categoryService = CategorySuggestionService();

  TransactionCandidate? processNotification(String title, String body) {
    final text = "$title $body";

    // 1. Anti-Spam & OTP Filter
    final ignoreReason = _getIgnoreReason(text);
    if (ignoreReason != null) {
      print("DetectionService: Ignored notification - $ignoreReason");
      return null;
    }

    // 2. Parse using ParserEngine
    final result = _parserEngine.process(text);
    if (result == null) return null;

    final isIncome = result.type == TransactionType.income;

    // 3. Category Suggestion
    final category = categoryService.suggestCategory(result.merchant, isIncome: isIncome);

    return TransactionCandidate(
      id: '${DateTime.now().millisecondsSinceEpoch}_${result.amount.toInt()}',
      amount: result.amount,
      merchant: result.merchant,
      bank: result.bankName,
      isIncome: isIncome,
      timestamp: DateTime.now(),
      rawText: text,
      suggestedCategory: category,
      account: result.account,
      balance: result.balance,
      rrn: result.rrn,
    );
  }

  String? _getIgnoreReason(String text) {
    final lower = text.toLowerCase();

    // Self App Notification Check (Prevent app from reading its own push notifications)
    if (lower.contains('expensemind') ||
        lower.contains('expense alert') ||
        lower.contains('credit alert') ||
        lower.contains('tap to view') ||
        lower.contains('tap add') ||
        lower.contains('alert:') ||
        lower.contains('💳')) {
      return 'ExpenseMind AI self-posted notification';
    }

    // OTP Check
    if (lower.contains('otp') ||
        lower.contains('verification code') ||
        lower.contains('one time password') ||
        lower.contains('do not share') ||
        lower.contains('security code')) {
      return 'Contains OTP or security verification code';
    }

    // Promotional Spam Check
    if (lower.contains('congratulations') ||
        lower.contains('loan approved') ||
        lower.contains('apply now') ||
        lower.contains('discount offer') ||
        lower.contains('cashback offer') ||
        lower.contains('credit card limit') ||
        lower.contains('pre-approved') ||
        lower.contains('claim reward')) {
      return 'Classified as promotional advertisement or spam';
    }

    // Financial Keyword Check
    final hasKeyword = lower.contains('sent') ||
        lower.contains('paid') ||
        lower.contains('transferred') ||
        lower.contains('debited') ||
        lower.contains('credited') ||
        lower.contains('withdrawn') ||
        lower.contains('deposited') ||
        lower.contains('spent') ||
        lower.contains('received') ||
        lower.contains('upi') ||
        lower.contains('imps') ||
        lower.contains('neft') ||
        lower.contains('rtgs') ||
        lower.contains('atm') ||
        lower.contains('pos') ||
        lower.contains('txn') ||
        lower.contains('a/c');

    if (!hasKeyword) {
      return 'No supported financial keywords found';
    }

    return null;
  }
}
