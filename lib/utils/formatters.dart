import 'package:intl/intl.dart';

class Formatters {
  static String currency(int amount, {String symbol = 'Rp'}) {
    final formatter = NumberFormat('#,###', 'id_ID');
    return '$symbol ${formatter.format(amount)}';
  }

  static String date(DateTime? date, {String format = 'dd MMM yyyy'}) {
    if (date == null) return '-';
    return DateFormat(format, 'id').format(date);
  }

  static String dateTime(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd MMM yyyy HH:mm', 'id').format(date);
  }

  static String points(int points) {
    final formatter = NumberFormat('#,###', 'id_ID');
    return formatter.format(points);
  }

  static String phoneNumber(String phone) {
    if (phone.startsWith('0')) {
      return '+62${phone.substring(1)}';
    }
    return phone;
  }
}
