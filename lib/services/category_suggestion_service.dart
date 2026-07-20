class CategorySuggestionService {
  final Map<String, String> _userCategoryMemory = {};

  static const List<String> availableCategories = [
    'Food',
    'Shopping',
    'Transport',
    'Fuel',
    'Bills',
    'Income',
    'Entertainment',
    'Health',
    'Salary',
    'Investments',
    'Other',
  ];

  String suggestCategory(String merchant, {bool isIncome = false}) {
    final lowerMerchant = merchant.toLowerCase().trim();

    // 1. User category memory check
    if (_userCategoryMemory.containsKey(lowerMerchant)) {
      return _userCategoryMemory[lowerMerchant]!;
    }

    if (isIncome) {
      if (lowerMerchant.contains('salary') || lowerMerchant.contains('payroll')) {
        return 'Salary';
      }
      return 'Income';
    }

    // 2. Keyword mappings
    if (lowerMerchant.contains('swiggy') ||
        lowerMerchant.contains('zomato') ||
        lowerMerchant.contains('food') ||
        lowerMerchant.contains('restaurant') ||
        lowerMerchant.contains('starbucks') ||
        lowerMerchant.contains('mcdonalds') ||
        lowerMerchant.contains('kfc') ||
        lowerMerchant.contains('dominos') ||
        lowerMerchant.contains('cafe')) {
      return 'Food';
    }

    if (lowerMerchant.contains('amazon') ||
        lowerMerchant.contains('flipkart') ||
        lowerMerchant.contains('myntra') ||
        lowerMerchant.contains('ajio') ||
        lowerMerchant.contains('meesho') ||
        lowerMerchant.contains('dmart') ||
        lowerMerchant.contains('d-mart') ||
        lowerMerchant.contains('store')) {
      return 'Shopping';
    }

    if (lowerMerchant.contains('uber') ||
        lowerMerchant.contains('ola') ||
        lowerMerchant.contains('rapido') ||
        lowerMerchant.contains('irctc') ||
        lowerMerchant.contains('redbus') ||
        lowerMerchant.contains('cab') ||
        lowerMerchant.contains('transport')) {
      return 'Transport';
    }

    if (lowerMerchant.contains('petrol') ||
        lowerMerchant.contains('fuel') ||
        lowerMerchant.contains('shell') ||
        lowerMerchant.contains('hpcl') ||
        lowerMerchant.contains('bpcl') ||
        lowerMerchant.contains('iocl')) {
      return 'Fuel';
    }

    if (lowerMerchant.contains('electricity') ||
        lowerMerchant.contains('water') ||
        lowerMerchant.contains('broadband') ||
        lowerMerchant.contains('wifi') ||
        lowerMerchant.contains('recharge') ||
        lowerMerchant.contains('jio') ||
        lowerMerchant.contains('airtel') ||
        lowerMerchant.contains('vi')) {
      return 'Bills';
    }

    if (lowerMerchant.contains('netflix') ||
        lowerMerchant.contains('spotify') ||
        lowerMerchant.contains('prime') ||
        lowerMerchant.contains('hotstar') ||
        lowerMerchant.contains('bookmyshow') ||
        lowerMerchant.contains('cinema')) {
      return 'Entertainment';
    }

    if (lowerMerchant.contains('apollo') ||
        lowerMerchant.contains('1mg') ||
        lowerMerchant.contains('pharmeasy') ||
        lowerMerchant.contains('pharmacy') ||
        lowerMerchant.contains('hospital')) {
      return 'Health';
    }

    return 'Other';
  }

  void rememberCategory(String merchant, String category) {
    final lower = merchant.toLowerCase().trim();
    if (lower.isNotEmpty && category.isNotEmpty) {
      _userCategoryMemory[lower] = category;
    }
  }
}
