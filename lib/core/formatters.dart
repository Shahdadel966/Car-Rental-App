import 'package:intl/intl.dart';
import 'app_config.dart';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String fmtDate(DateTime d) => DateFormat('MMM d, yyyy').format(d);

String fmtRange(DateTime a, DateTime b) =>
    '${DateFormat('MMM d').format(a)} - ${fmtDate(b)}';

String fmtMoney(double v) {
  final s = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
  return '$s ${AppConfig.currency}';
}
