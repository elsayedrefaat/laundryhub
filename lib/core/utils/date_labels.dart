/// Short, uppercase-free weekday/month labels shared by any widget that
/// needs to format a date without pulling in the `intl` package for a
/// handful of fixed English labels (e.g. the Create Order flow's date
/// chips and schedule summary).
abstract final class DateLabels {
  static const weekdaysShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const monthsShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String weekday(DateTime date) => weekdaysShort[date.weekday - 1];

  static String month(DateTime date) => monthsShort[date.month - 1];

  /// e.g. "Fri, Oct 6".
  static String mediumDate(DateTime date) => '${weekday(date)}, ${month(date)} ${date.day}';
}
