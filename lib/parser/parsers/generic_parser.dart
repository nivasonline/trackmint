import '../bank_parser.dart';

class GenericParser implements BankParser {
  @override
  String get name => 'Generic Fallback Parser';

  @override
  bool canParse(String text) {
    return true; // Matches any remaining SMS / Notification text
  }

  @override
  ParsedResult? parse(String text) {
    final lower = text.toLowerCase();

    // 1. Extract Amount
    final amountRegex = RegExp(
      r'(?:Sent|Paid|Transferred|Debited|Credited|Withdrawn|Deposited|Spent|Received)?\s*(?:Rs\.?|INR|\u20B9)\.?\s*([0-9,]+(?:\.[0-9]{1,2})?)',
      caseSensitive: false,
    );
    final amountMatch = amountRegex.firstMatch(text);
    if (amountMatch == null) return null;

    final amountStr = amountMatch.group(1)?.replaceAll(',', '');
    final amount = double.tryParse(amountStr ?? '');
    if (amount == null || amount <= 0) return null;

    // 2. Transaction Type
    TransactionType type = TransactionType.expense;
    if (lower.contains('credited') ||
        lower.contains('received') ||
        lower.contains('deposited') ||
        lower.contains('cashback')) {
      type = TransactionType.income;
    }

    // 3. Extract Account
    String? account;
    final accountRegex = RegExp(
      r'(?:a/c|account|acct)\s*\*?X*([0-9]{3,4})',
      caseSensitive: false,
    );
    final accountMatch = accountRegex.firstMatch(text);
    if (accountMatch != null) account = '*${accountMatch.group(1)}';

    // 4. Extract Balance
    double? balance;
    final balRegex = RegExp(
      r'(?:Avl Bal|Available Balance|Bal:?|Bal\.?)\s*(?:Rs\.?|INR|\u20B9)\.?\s*([0-9,]+(?:\.[0-9]{1,2})?)',
      caseSensitive: false,
    );
    final balMatch = balRegex.firstMatch(text);
    if (balMatch != null) {
      balance = double.tryParse(balMatch.group(1)?.replaceAll(',', '') ?? '');
    }

    // 5. Extract RRN
    String? rrn;
    final rrnRegex = RegExp(
      r'(?:RRN|Ref|Txn|Reference|UPI Ref)\s*(?:No\.?)?\s*:?\s*([A-Za-z0-9]{6,20})',
      caseSensitive: false,
    );
    final rrnMatch = rrnRegex.firstMatch(text);
    if (rrnMatch != null) rrn = rrnMatch.group(1);

    // 6. Extract Merchant
    String merchant = 'Bank Transaction';
    final merchantRegex = RegExp(
      r'(?:to|at|vpa|towards|info:)\s+([A-Za-z0-9\.\s@_-]{3,40}?)(?=\.RRN|\.Avl|\.Not|\.Ref|\.Txn|\.Bal|\s+RRN|\s+Avl|$)',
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
      bankName: 'Bank Account',
      account: account,
      balance: balance,
      rrn: rrn,
      parserName: name,
    );
  }
}
