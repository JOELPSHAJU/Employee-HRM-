import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

enum AttendanceStatus { present, absent, late, halfDay, holiday, weekend }

class AttendanceRecord {
  final String id;
  final String employeeId;
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final AttendanceStatus status;
  final String? notes;

  const AttendanceRecord({
    required this.id,
    required this.employeeId,
    required this.date,
    this.checkIn,
    this.checkOut,
    required this.status,
    this.notes,
  });

  Duration get workedHours {
    if (checkIn == null || checkOut == null) return Duration.zero;
    return checkOut!.difference(checkIn!);
  }

  String get workedHoursStr {
    final h = workedHours.inHours;
    final m = workedHours.inMinutes.remainder(60);
    return '${h}h ${m}m';
  }

  Color get statusColor {
    switch (status) {
      case AttendanceStatus.present:
        return AppColors.present;
      case AttendanceStatus.absent:
        return AppColors.absent;
      case AttendanceStatus.late:
        return AppColors.late;
      case AttendanceStatus.halfDay:
        return AppColors.halfDay;
      case AttendanceStatus.holiday:
        return AppColors.holiday;
      case AttendanceStatus.weekend:
        return AppColors.weekend;
    }
  }

  String get statusLabel {
    switch (status) {
      case AttendanceStatus.present:
        return 'Present';
      case AttendanceStatus.absent:
        return 'Absent';
      case AttendanceStatus.late:
        return 'Late';
      case AttendanceStatus.halfDay:
        return 'Half Day';
      case AttendanceStatus.holiday:
        return 'Holiday';
      case AttendanceStatus.weekend:
        return 'Weekend';
    }
  }
}

// Generate mock attendance for current month
List<AttendanceRecord> generateMockAttendance(String employeeId) {
  final now = DateTime.now();
  final records = <AttendanceRecord>[];
  final statuses = [
    AttendanceStatus.present,
    AttendanceStatus.present,
    AttendanceStatus.present,
    AttendanceStatus.present,
    AttendanceStatus.late,
    AttendanceStatus.present,
    AttendanceStatus.absent,
    AttendanceStatus.present,
    AttendanceStatus.halfDay,
    AttendanceStatus.present,
  ];

  for (int i = 1; i <= now.day; i++) {
    final date = DateTime(now.year, now.month, i);
    final weekday = date.weekday;

    if (weekday == DateTime.saturday || weekday == DateTime.sunday) {
      records.add(AttendanceRecord(
        id: 'att_${employeeId}_${i}',
        employeeId: employeeId,
        date: date,
        status: AttendanceStatus.weekend,
      ));
    } else {
      final status = statuses[i % statuses.length];
      DateTime? checkIn;
      DateTime? checkOut;

      if (status == AttendanceStatus.present || status == AttendanceStatus.late) {
        final hour = status == AttendanceStatus.late ? 10 : 9;
        final minute = status == AttendanceStatus.late ? 15 : (i * 7 % 30);
        checkIn = DateTime(now.year, now.month, i, hour, minute);
        checkOut = DateTime(now.year, now.month, i, 17, 30 + (i % 30));
      } else if (status == AttendanceStatus.halfDay) {
        checkIn = DateTime(now.year, now.month, i, 9, 0);
        checkOut = DateTime(now.year, now.month, i, 13, 0);
      }

      records.add(AttendanceRecord(
        id: 'att_${employeeId}_${i}',
        employeeId: employeeId,
        date: date,
        checkIn: checkIn,
        checkOut: i == now.day ? null : checkOut,
        status: status,
      ));
    }
  }

  return records;
}
