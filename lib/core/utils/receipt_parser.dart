import 'package:get_slip_mobile_application/models/models.dart';

class ReceiptParser {
  static final _datePatterns = [
    RegExp(r'(\d{1,2})[/.-](\d{1,2})[/.-](\d{2,4})'),
    RegExp(r'(\d{4})[/.-](\d{1,2})[/.-](\d{1,2})'),
  ];

  static final _pricePattern = RegExp(r'\$?\s*(\d+\.\d{2})');

  static final _totalKeywords = [
    'total',
    'amount due',
    'balance due',
    'grand total',
  ];

  static final _subtotalKeywords = ['subtotal', 'sub total', 'sub-total'];
  static final _taxKeywords = ['tax', 'sales tax', 'vat'];

  static ParsedReceipt parse(String rawText) {
    final lines = rawText
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final storeName = _extractStoreName(lines);
    final date = _extractDate(rawText);
    final total = _extractLabeledAmount(lines, _totalKeywords) ??
        _extractLastPrice(lines) ??
        0;
    final subtotal = _extractLabeledAmount(lines, _subtotalKeywords) ?? total;
    final tax = _extractLabeledAmount(lines, _taxKeywords) ?? 0;
    final items = _extractItems(lines);

    return ParsedReceipt(
      storeName: storeName,
      date: date ?? DateTime.now(),
      subtotal: subtotal,
      tax: tax,
      total: total,
      items: items,
      rawText: rawText,
    );
  }

  static String _extractStoreName(List<String> lines) {
    if (lines.isEmpty) return 'Unknown Store';

    for (final line in lines.take(5)) {
      if (line.length >= 3 &&
          !_looksLikeDate(line) &&
          !_looksLikePriceOnly(line) &&
          !line.toLowerCase().contains('receipt')) {
        return line;
      }
    }
    return lines.first;
  }

  static DateTime? _extractDate(String text) {
    for (final pattern in _datePatterns) {
      final match = pattern.firstMatch(text);
      if (match == null) continue;

      try {
        if (match.groupCount >= 3) {
          final g1 = int.parse(match.group(1)!);
          final g2 = int.parse(match.group(2)!);
          final g3Raw = match.group(3)!;
          final g3 = int.parse(g3Raw);

          if (g3Raw.length == 4) {
            // Assume MM/DD/YYYY if g1 <= 12
            if (g1 <= 12 && g2 > 12) {
              return DateTime(g3, g1, g2); 
            } else if (g1 > 12) {
              return DateTime(g3, g2, g1);
            }
            // default to MM/DD
            return DateTime(g3, g1, g2);
          }
          if (g1 > 12) {
            return DateTime(2000 + g3, g2, g1);
          }
          return DateTime(g3 < 100 ? 2000 + g3 : g3, g1, g2);
        }
      } catch (_) {
        continue;
      }
    }
    return null;
  }

  static double? _extractLabeledAmount(
    List<String> lines,
    List<String> keywords,
  ) {
    for (final line in lines) {
      final lower = line.toLowerCase();
      if (keywords.any((kw) => RegExp(r'\b' + kw + r'\b').hasMatch(lower))) {
        final price = _extractPriceFromLine(line);
        if (price != null) return price;
      }
    }
    return null;
  }

  static double? _extractLastPrice(List<String> lines) {
    for (final line in lines.reversed) {
      final price = _extractPriceFromLine(line);
      if (price != null && price > 0) return price;
    }
    return null;
  }

  static double? _extractPriceFromLine(String line) {
    final matches = _pricePattern.allMatches(line).toList();
    if (matches.isEmpty) return null;
    return double.tryParse(matches.last.group(1)!);
  }

  static List<ReceiptItem> _extractItems(List<String> lines) {
    final items = <ReceiptItem>[];

    for (final line in lines) {
      final lower = line.toLowerCase();
      if (_totalKeywords.any(lower.contains) ||
          _subtotalKeywords.any(lower.contains) ||
          _taxKeywords.any(lower.contains) ||
          lower.contains('change') ||
          lower.contains('cash') ||
          lower.contains('card')) {
        continue;
      }

      final price = _extractPriceFromLine(line);
      if (price == null || price <= 0) continue;

      var name = line.replaceAll(_pricePattern, '').trim();
      name = name.replaceAll(RegExp(r'\s+'), ' ');
      if (name.length < 2) continue;

      final qtyMatch = RegExp(r'(\d+)\s*[xX@]\s*').firstMatch(name);
      var quantity = 1;
      if (qtyMatch != null) {
        quantity = int.tryParse(qtyMatch.group(1)!) ?? 1;
        name = name.replaceFirst(qtyMatch.group(0)!, '').trim();
      }

      items.add(ReceiptItem(name: name, quantity: quantity, price: price));
    }

    return items.take(20).toList();
  }

  static bool _looksLikeDate(String line) =>
      _datePatterns.any((pattern) => pattern.hasMatch(line));

  static bool _looksLikePriceOnly(String line) {
    final cleaned = line.replaceAll(_pricePattern, '').trim();
    return cleaned.isEmpty;
  }
}
