import 'package:intl/intl.dart';

String formatMediumDateTime(DateTime dateTime) {
  return DateFormat('MMM d, h:mm a').format(dateTime.toLocal());
}
