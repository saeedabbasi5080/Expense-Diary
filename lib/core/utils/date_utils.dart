import 'package:shamsi_date/shamsi_date.dart';

abstract final class JalaliUtils {
  static const jMonths = [
    'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
    'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند',
  ];

  static String toPersianDigits(Object input) {
    const map = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    return input.toString().replaceAllMapped(
          RegExp(r'\d'),
          (m) => map[int.parse(m.group(0)!)],
        );
  }

  static String formatToman(num amount) {
    final rounded = amount.round();
    final withSep = rounded.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}٬',
        );
    return toPersianDigits(withSep);
  }

  static Jalali toJalali(DateTime date) => Jalali.fromDateTime(date);

  static String formatJalaliDate(DateTime date, {bool withYear = true}) {
    final j = toJalali(date);
    final base = '${toPersianDigits(j.day)} ${jMonths[j.month - 1]}';
    return withYear ? '$base ${toPersianDigits(j.year)}' : base;
  }

  static String toAsciiDigits(String input) {
    const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    var result = input;
    for (var i = 0; i < 10; i++) {
      result = result.replaceAll(persian[i], '$i');
    }
    return result.replaceAll(RegExp(r'[^\d]'), '');
  }

  static String formatJalaliShort(DateTime date) {
    final j = toJalali(date);
    final month = jMonths[j.month - 1];
    final shortMonth = month.length <= 3 ? month : month.substring(0, 3);
    return '${toPersianDigits(j.day)} $shortMonth';
  }

  static String currentJalaliMonthLabel() {
    final j = toJalali(DateTime.now());
    return '${jMonths[j.month - 1]} ${toPersianDigits(j.year)}';
  }

  static bool isSameJalaliMonth(DateTime a, DateTime b) {
    final ja = toJalali(a);
    final jb = toJalali(b);
    return ja.year == jb.year && ja.month == jb.month;
  }

  static DateTime startOfDay(DateTime d) =>
      DateTime(d.year, d.month, d.day);

  static DateTime endOfDay(DateTime d) =>
      DateTime(d.year, d.month, d.day, 23, 59, 59, 999);

  static DateTime rangeStart(String range) {
    final now = DateTime.now();
    switch (range) {
      case 'today':
        return startOfDay(now);
      case 'week':
        return startOfDay(now.subtract(const Duration(days: 6)));
      case 'month':
        return startOfDay(now.subtract(const Duration(days: 29)));
      case 'year':
        return startOfDay(DateTime(now.year - 1, now.month, now.day));
      default:
        return startOfDay(now.subtract(const Duration(days: 29)));
    }
  }
}
