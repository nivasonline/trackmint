enum TransactionType { expense, income }

class ParsedResult {
  final double amount;
  final TransactionType type;
  final String merchant;
  final String bankName;
  final String? account;
  final double? balance;
  final String? rrn;
  final String parserName;

  const ParsedResult({
    required this.amount,
    required this.type,
    required this.merchant,
    required this.bankName,
    this.account,
    this.balance,
    this.rrn,
    required this.parserName,
  });
}

abstract class BankParser {
  String get name;
  bool canParse(String text);
  ParsedResult? parse(String text);
}
