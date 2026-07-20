import 'bank_parser.dart';
import 'parsers/axis_parser.dart';
import 'parsers/generic_parser.dart';
import 'parsers/hdfc_parser.dart';
import 'parsers/icici_parser.dart';
import 'parsers/sbi_parser.dart';

class ParserEngine {
  ParserEngine() {
    _registerParsers();
  }

  final List<BankParser> _parsers = [];

  void _registerParsers() {
    _parsers.addAll([
      SbiParser(),
      HdfcParser(),
      IciciParser(),
      AxisParser(),
      GenericParser(),
    ]);
  }

  ParsedResult? process(String text) {
    for (final parser in _parsers) {
      if (parser.canParse(text)) {
        final result = parser.parse(text);
        if (result != null) {
          return result;
        }
      }
    }
    return null;
  }
}
