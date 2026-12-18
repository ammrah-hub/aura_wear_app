import 'package:intl/intl.dart';

/// Formatting helpers for PKR currency, dates, and measurement readouts.
class AuraFormatters {
  AuraFormatters._();

  static final NumberFormat _pkrFormat = NumberFormat('#,##0', 'en_US');
  static final DateFormat _shortDateFormat = DateFormat('MMM dd, yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('MMM dd • hh:mm a');

  static String pkr(num amount) => 'PKR ${_pkrFormat.format(amount.round())}';

  static String compactPkr(num amount) {
    if (amount >= 1000000) {
      return 'PKR ${(amount / 1000000).toStringAsFixed(2)}M';
    }
    if (amount >= 100000) {
      return 'PKR ${(amount / 1000).toStringAsFixed(1)}K';
    }
    return pkr(amount);
  }

  static String shortDate(DateTime date) => _shortDateFormat.format(date);

  static String dateTime(DateTime date) => _dateTimeFormat.format(date);

  static String inches(double value) => '${value.toStringAsFixed(value % 1 == 0 ? 1 : 1)}"';
}
