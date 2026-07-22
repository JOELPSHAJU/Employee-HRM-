import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class AppUtils {
  AppUtils._();

  static String formatDate(DateTime date) =>
      DateFormat(AppConstants.dateFormatDisplay).format(date);

  static String formatDateApi(DateTime date) =>
      DateFormat(AppConstants.dateFormatApi).format(date);

  static String formatTime(DateTime dateTime) =>
      DateFormat(AppConstants.timeFormat).format(dateTime);

  static String formatDateTime(DateTime dateTime) =>
      DateFormat(AppConstants.dateTimeFormat).format(dateTime);

  static String formatMonthYear(DateTime date) =>
      DateFormat(AppConstants.monthYear).format(date);

  static int daysBetween(DateTime from, DateTime to) =>
      to.difference(from).inDays + 1;

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isWeekend(DateTime date) =>
      date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;

  static String getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  static String getRoleDisplayName(String role) {
    switch (role) {
      case AppConstants.roleAdmin:
        return 'Administrator';
      case AppConstants.roleHR:
        return 'HR Manager';
      case AppConstants.roleEmployee:
        return 'Employee';
      default:
        return role;
    }
  }
}
