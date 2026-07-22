import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

enum LeaveStatus { pending, approved, rejected, cancelled }
enum LeaveType { annual, sick, casual, maternityPaternity, emergency, unpaid }

class LeaveModel {
  final String id;
  final String employeeId;
  final String employeeName;
  final LeaveType type;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final LeaveStatus status;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? reviewComment;
  final DateTime appliedAt;

  const LeaveModel({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.reviewedBy,
    this.reviewedAt,
    this.reviewComment,
    required this.appliedAt,
  });

  int get totalDays =>
      endDate.difference(startDate).inDays + 1;

  String get typeLabel {
    switch (type) {
      case LeaveType.annual:
        return 'Annual Leave';
      case LeaveType.sick:
        return 'Sick Leave';
      case LeaveType.casual:
        return 'Casual Leave';
      case LeaveType.maternityPaternity:
        return 'Maternity/Paternity';
      case LeaveType.emergency:
        return 'Emergency Leave';
      case LeaveType.unpaid:
        return 'Unpaid Leave';
    }
  }

  Color get statusColor {
    switch (status) {
      case LeaveStatus.pending:
        return AppColors.warning;
      case LeaveStatus.approved:
        return AppColors.success;
      case LeaveStatus.rejected:
        return AppColors.error;
      case LeaveStatus.cancelled:
        return AppColors.textMuted;
    }
  }

  String get statusLabel {
    switch (status) {
      case LeaveStatus.pending:
        return 'Pending';
      case LeaveStatus.approved:
        return 'Approved';
      case LeaveStatus.rejected:
        return 'Rejected';
      case LeaveStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get typeColor {
    switch (type) {
      case LeaveType.annual:
        return AppColors.primary;
      case LeaveType.sick:
        return AppColors.error;
      case LeaveType.casual:
        return AppColors.info;
      case LeaveType.maternityPaternity:
        return AppColors.design;
      case LeaveType.emergency:
        return AppColors.warning;
      case LeaveType.unpaid:
        return AppColors.textMuted;
    }
  }

  LeaveModel copyWith({
    LeaveStatus? status,
    String? reviewedBy,
    DateTime? reviewedAt,
    String? reviewComment,
  }) {
    return LeaveModel(
      id: id,
      employeeId: employeeId,
      employeeName: employeeName,
      type: type,
      startDate: startDate,
      endDate: endDate,
      reason: reason,
      status: status ?? this.status,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewComment: reviewComment ?? this.reviewComment,
      appliedAt: appliedAt,
    );
  }
}

final mockLeaves = [
  LeaveModel(
    id: 'lv_001',
    employeeId: 'emp_003',
    employeeName: 'Marcus Johnson',
    type: LeaveType.annual,
    startDate: DateTime.now().add(const Duration(days: 5)),
    endDate: DateTime.now().add(const Duration(days: 9)),
    reason: 'Family vacation to Europe. Need time off for travel.',
    status: LeaveStatus.pending,
    appliedAt: DateTime.now().subtract(const Duration(days: 1)),
  ),
  LeaveModel(
    id: 'lv_002',
    employeeId: 'emp_004',
    employeeName: 'Priya Patel',
    type: LeaveType.maternityPaternity,
    startDate: DateTime.now().subtract(const Duration(days: 14)),
    endDate: DateTime.now().add(const Duration(days: 76)),
    reason: 'Maternity leave — welcoming a new baby.',
    status: LeaveStatus.approved,
    reviewedBy: 'Sarah Chen',
    reviewedAt: DateTime.now().subtract(const Duration(days: 20)),
    reviewComment: 'Congratulations! Leave approved.',
    appliedAt: DateTime.now().subtract(const Duration(days: 30)),
  ),
  LeaveModel(
    id: 'lv_003',
    employeeId: 'emp_007',
    employeeName: 'David Kim',
    type: LeaveType.sick,
    startDate: DateTime.now().subtract(const Duration(days: 3)),
    endDate: DateTime.now().subtract(const Duration(days: 1)),
    reason: 'Severe flu and fever. Doctor advised rest.',
    status: LeaveStatus.approved,
    reviewedBy: 'Sarah Chen',
    reviewedAt: DateTime.now().subtract(const Duration(days: 3)),
    reviewComment: 'Approved. Get well soon.',
    appliedAt: DateTime.now().subtract(const Duration(days: 3)),
  ),
  LeaveModel(
    id: 'lv_004',
    employeeId: 'emp_006',
    employeeName: 'Emily Rodriguez',
    type: LeaveType.casual,
    startDate: DateTime.now().add(const Duration(days: 2)),
    endDate: DateTime.now().add(const Duration(days: 2)),
    reason: 'Personal errands and appointment.',
    status: LeaveStatus.rejected,
    reviewedBy: 'Alex Thompson',
    reviewedAt: DateTime.now().subtract(const Duration(hours: 6)),
    reviewComment: 'Critical project deadline that week. Please reschedule.',
    appliedAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
  LeaveModel(
    id: 'lv_005',
    employeeId: 'emp_003',
    employeeName: 'Marcus Johnson',
    type: LeaveType.emergency,
    startDate: DateTime.now().subtract(const Duration(days: 10)),
    endDate: DateTime.now().subtract(const Duration(days: 8)),
    reason: 'Family emergency — hospitalization of parent.',
    status: LeaveStatus.approved,
    reviewedBy: 'Sarah Chen',
    reviewedAt: DateTime.now().subtract(const Duration(days: 10)),
    reviewComment: 'Approved immediately. Take care.',
    appliedAt: DateTime.now().subtract(const Duration(days: 10)),
  ),
];
