import 'package:intl/intl.dart';

class DateFormatters {
  DateFormatters._();

  static final _monthYear = DateFormat('MMMM yyyy');
  static final _shortDate = DateFormat('MMM d, yyyy');
  static final _mediumDate = DateFormat('MMM d, yyyy');

  static String monthYear(DateTime date) => _monthYear.format(date);

  static String shortDate(DateTime date) => _shortDate.format(date);

  static String mediumDate(DateTime date) => _mediumDate.format(date);

  static String cashValue(int points) {
    final dollars = points / 1000;
    return '\$${dollars.toStringAsFixed(2)}';
  }

  static String points(int value) {
    final formatter = NumberFormat('#,###');
    return formatter.format(value);
  }
}
