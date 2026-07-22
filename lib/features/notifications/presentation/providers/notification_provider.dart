import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';

enum NotificationType { leaveRequest, leaveApproval, attendance, announcement, reminder }

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final String? actionRoute;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.timestamp,
    required this.isRead,
    this.actionRoute,
  });

  Color get typeColor {
    switch (type) {
      case NotificationType.leaveRequest:
        return AppColors.warning;
      case NotificationType.leaveApproval:
        return AppColors.success;
      case NotificationType.attendance:
        return AppColors.primary;
      case NotificationType.announcement:
        return AppColors.accent;
      case NotificationType.reminder:
        return AppColors.info;
    }
  }

  IconData get typeIcon {
    switch (type) {
      case NotificationType.leaveRequest:
        return Icons.event_note_rounded;
      case NotificationType.leaveApproval:
        return Icons.check_circle_rounded;
      case NotificationType.attendance:
        return Icons.access_time_rounded;
      case NotificationType.announcement:
        return Icons.campaign_rounded;
      case NotificationType.reminder:
        return Icons.notifications_rounded;
    }
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      body: body,
      type: type,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
      actionRoute: actionRoute,
    );
  }
}

final _mockNotifications = [
  NotificationModel(
    id: 'notif_001',
    title: 'Leave Request Submitted',
    body: 'Marcus Johnson has applied for 5 days annual leave starting Jul 27.',
    type: NotificationType.leaveRequest,
    timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
    isRead: false,
    actionRoute: '/leaves',
  ),
  NotificationModel(
    id: 'notif_002',
    title: 'Leave Approved ✓',
    body: 'Your emergency leave request has been approved by Sarah Chen.',
    type: NotificationType.leaveApproval,
    timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    isRead: false,
    actionRoute: '/leaves',
  ),
  NotificationModel(
    id: 'notif_003',
    title: 'Attendance Reminder',
    body: 'Don\'t forget to clock out before 6:00 PM today.',
    type: NotificationType.reminder,
    timestamp: DateTime.now().subtract(const Duration(hours: 4)),
    isRead: true,
  ),
  NotificationModel(
    id: 'notif_004',
    title: '📢 Company Announcement',
    body: 'Q3 all-hands meeting scheduled for Friday, August 2nd at 3:00 PM.',
    type: NotificationType.announcement,
    timestamp: DateTime.now().subtract(const Duration(days: 1)),
    isRead: true,
  ),
  NotificationModel(
    id: 'notif_005',
    title: 'Late Arrival Noted',
    body: 'Your check-in today was recorded at 10:15 AM (15 minutes late).',
    type: NotificationType.attendance,
    timestamp: DateTime.now().subtract(const Duration(days: 2)),
    isRead: true,
  ),
  NotificationModel(
    id: 'notif_006',
    title: 'New Policy Update',
    body: 'The remote work policy has been updated. Please review the new guidelines.',
    type: NotificationType.announcement,
    timestamp: DateTime.now().subtract(const Duration(days: 3)),
    isRead: true,
  ),
  NotificationModel(
    id: 'notif_007',
    title: 'Leave Request Pending',
    body: 'Emily Rodriguez has requested casual leave for July 24. Action required.',
    type: NotificationType.leaveRequest,
    timestamp: DateTime.now().subtract(const Duration(days: 4)),
    isRead: true,
    actionRoute: '/leaves',
  ),
];

class NotificationNotifier extends StateNotifier<List<NotificationModel>> {
  NotificationNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    await Future.delayed(const Duration(milliseconds: 500));
    state = List.from(_mockNotifications);
  }

  void markAsRead(String id) {
    state = state.map((n) => n.id == id ? n.copyWith(isRead: true) : n).toList();
  }

  void markAllAsRead() {
    state = state.map((n) => n.copyWith(isRead: true)).toList();
  }

  int get unreadCount => state.where((n) => !n.isRead).length;

  void addNotification(NotificationModel notification) {
    state = [notification, ...state];
  }
}

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, List<NotificationModel>>((ref) {
  return NotificationNotifier();
});

final unreadCountProvider = Provider<int>((ref) {
  return ref.watch(notificationProvider).where((n) => !n.isRead).length;
});
