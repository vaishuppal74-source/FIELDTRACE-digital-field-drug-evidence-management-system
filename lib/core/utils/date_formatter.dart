import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final DateFormat _full = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _short = DateFormat('dd MMM yyyy');
  static final DateFormat _time = DateFormat('hh:mm a');

  static String full(DateTime dt) => _full.format(dt);
  static String short(DateTime dt) => _short.format(dt);
  static String time(DateTime dt) => _time.format(dt);
}
