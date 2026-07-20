import '../bank_parser.dart';

class SbiParser implements BankParser {
  @override
  String get name => 'SBI Parser';

  @override
  bool canParse(String text) {
    final lower = text.toLowerCase();
    return lower.contains('sbi') || lower.contains('state bank');
  }

  @override
  ParsedResult? parse(String text) {
    final lower = text.toLowerCase();

    final amountRegex = RegExp(
      r'(?:Sent|Paid|Transferred|Debited|Credited|Withdrawn|Deposited|Spent|Received)?\s*(?:Rs\.?|INR|\u20B9)\.?\s*([0-9,]+(?:\.[0-9]{1,2})?)',
      caseSensitive: false,
    );
    final amountMatch = amountRegex.firstMatch(text);
    if (amountMatch == null) return null;

    final amountStr = amountMatch.group(1)?.replaceAll(',', '');
    final amount = double.tryParse(amountStr ?? '');
    if (amount == null || amount <= 0) return null;

    TransactionType type = TransactionType.expense;
    if (lower.contains('credited') || lower.contains('received')) {
      type = TransactionType.income;
    }

    String? account;
    final accountRegex = RegExp(
      r'(?:A/c|A/C|Account)\s*\*?X*([0-9]{3,4})',
      caseSensitive: false,
    );
    final accountMatch = accountRegex.firstMatch(text);
    if (accountMatch != null) account = '*${accountMatch.group(1)}';

    double? balance;
    final balRegex = RegExp(
      r'(?:Avl Bal|Bal:?)\s*(?:Rs\.?|INR|\u20B9)\.?\s*([0-9,]+(?:\.[0-9]{1,2})?)',
      caseSensitive: false,
    );
    final balMatch = balRegex.firstMatch(text);
    if (balMatch != null) {
      balance = double.tryParse(balMatch.group(1)?.replaceAll(',', '') ?? '');
    }

    String merchant = 'SBI Transaction';
    final merchantRegex = RegExp(
      r'(?:to|VPA|at)\s+([A-Za-z0-9\.\s@_-]{3,35}?)(?=\.RRN|\.Avl|\.Ref|\.Txn|Ref:|Txn:|$)',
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
      bankName: 'SBI',
      account: account,
      balance: balance,
      parserName: name,
    );
  }
}
