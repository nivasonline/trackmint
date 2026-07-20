import '../bank_parser.dart';

class HdfcParser implements BankParser {
  @override
  String get name => 'HDFC Parser';

  @override
  bool canParse(String text) {
    final lower = text.toLowerCase();
    return lower.contains('hdfc');
  }

  @override
  ParsedResult? parse(String text) {
    final lower = text.toLowerCase();

    final amountRegex = RegExp(
      r'(?:Rs\.?|INR|\u20B9)\.?\s*([0-9,]+(?:\.[0-9]{1,2})?)',
      caseSensitive: false,
    );
    final amountMatch = amountRegex.firstMatch(text);
    if (amountMatch == null) return null;

    final amountStr = amountMatch.group(1)?.replaceAll(',', '');
    final amount = double.tryParse(amountStr ?? '');
    if (amount == null || amount <= 0) return null;

    TransactionType type = TransactionType.expense;
    if (lower.contains('credited') || lower.contains('deposited') || lower.contains('received')) {
      type = TransactionType.income;
    }

    String? account;
    final accountRegex = RegExp(
      r'(?:a/c|account|card)\s*\*?X*([0-9]{3,4})',
      caseSensitive: false,
    );
    final accountMatch = accountRegex.firstMatch(text);
    if (accountMatch != null) account = '*${accountMatch.group(1)}';

    String merchant = 'HDFC Transaction';
    final merchantRegex = RegExp(
      r'(?:to|at|vpa)\s+([A-Za-z0-9\.\s@_-]{3,35}?)(?=\.|\s+on|\s+avail|\s+bal|$)',
      caseSensitive: false,
    );
    final merchantMatch = merchantRegex.firstMatch(text);
    if (merchantMatch != null) {
      final raw = merchantMatch.group(1)?.trim() ?? '';
      if (raw.isNotEmpty) merchant = raw;
    }

    return ParsedResult(
      amount: amount,
      type: type,
      merchant: merchant,
      bankName: 'HDFC Bank',
      account: account,
      parserName: name,
    );
  }
}
