import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/stat_card.dart';
import '../../../../shared/widgets/avatar_widget.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../attendance/presentation/providers/attendance_provider.dart';
import '../../../leaves/presentation/providers/leave_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../leaves/data/models/leave_model.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final role = ref.watch(userRoleProvider);
    final attendance = ref.watch(attendanceProvider);
    final leaves = ref.watch(leaveProvider);
    final unread = ref.watch(unreadCountProvider);

    if (user == null) return const SizedBox.shrink();

    final greeting = _getGreeting();

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: _buildHeader(context, user, role, unread, ref),
          ),

          // Stats
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  _buildStatsRow(context, attendance, leaves, role),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // Clock In/Out Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildAttendanceCard(context, ref, attendance),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // Quick Actions
          SliverToBoxAdapter(
            child: _buildQuickActions(context, ref, role),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // Pending Leaves (for HR/Admin)
          if (role.canApproveLeaves && leaves.pendingLeaves.isNotEmpty)
            SliverToBoxAdapter(
              child: _buildPendingLeaves(context, ref, leaves.pendingLeaves),
            ),

          // Recent Activity
          SliverToBoxAdapter(
            child: _buildRecentActivity(context),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserModel user, UserRole role,
      int unread, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F0F28), Color(0xFF1A1A35)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getGreeting(),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.name.split(' ').first + ' 👋',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: role.color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: role.color.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(role.icon, color: role.color, size: 12),
                          const SizedBox(width: 4),
                          Text(
                            role.displayName,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: role.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  // Notification bell
                  Stack(
                    children: [
                      GestureDetector(
                        onTap: () => context.push('/notifications'),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.cardDark,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.glassBorder),
                          ),
                          child: const Icon(
                            Icons.notifications_outlined,
                            color: AppColors.textSecondary,
                            size: 22,
                          ),
                        ),
                      ),
                      if (unread > 0)
                        Positioned(
                          right: 4,
                          top: 4,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: const BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                unread > 9 ? '9+' : '$unread',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  AvatarWidget(
                    name: user.name,
                    size: 44,
                    onTap: () => context.push('/profile'),
                  ),
                ],
              ),
            ],
          ),

          // Date display
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.glassWhite,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calendar_today_rounded,
                    color: AppColors.primaryLight, size: 14),
                const SizedBox(width: 8),
                Text(
                  DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now()),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fade(duration: 400.ms);
  }

  Widget _buildStatsRow(BuildContext context, AttendanceState attendance,
      LeaveState leaves, UserRole role) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Overview',
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: 'Present Today',
                value: '${attendance.presentCount}',
                icon: Icons.check_circle_rounded,
                color: AppColors.success,
                subtitle: '+2',
              ).animate(delay: 100.ms).slideY(begin: 0.3).fade(),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                title: 'On Leave',
                value: '${attendance.absentCount}',
                icon: Icons.beach_access_rounded,
                color: AppColors.warning,
              ).animate(delay: 200.ms).slideY(begin: 0.3).fade(),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                title: 'Pending',
                value: '${leaves.pendingLeaves.length}',
                icon: Icons.pending_actions_rounded,
                color: AppColors.accent,
                subtitle: role.canApproveLeaves ? 'Review' : null,
              ).animate(delay: 300.ms).slideY(begin: 0.3).fade(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAttendanceCard(
      BuildContext context, WidgetRef ref, AttendanceState attendance) {
    final isClockedIn = attendance.isClockedIn;
    final clockInTime = attendance.clockInTime;

    return GradientCard(
      gradient: isClockedIn
          ? AppColors.successGradient
          : AppColors.primaryGradient,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isClockedIn ? 'You\'re Clocked In' : 'Clock In to Start',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isClockedIn
                      ? 'Since ${DateFormat('HH:mm').format(clockInTime!)}'
                      : 'Tap to record your attendance',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () async {
              if (isClockedIn) {
                await ref.read(attendanceProvider.notifier).clockOut();
              } else {
                await ref.read(attendanceProvider.notifier).clockIn();
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    isClockedIn
                        ? Icons.logout_rounded
                        : Icons.login_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isClockedIn ? 'Clock Out' : 'Clock In',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate(delay: 350.ms).slideY(begin: 0.3).fade();
  }

  Widget _buildQuickActions(
      BuildContext context, WidgetRef ref, UserRole role) {
    final actions = [
      (
        'Employees',
        Icons.people_rounded,
        AppColors.engineering,
        '/employees'
      ),
      (
        'Attendance',
        Icons.access_time_rounded,
        AppColors.primary,
        '/attendance'
      ),
      ('My Leaves', Icons.beach_access_rounded, AppColors.warning, '/leaves'),
      ('Documents', Icons.folder_rounded, AppColors.success, '/documents'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Quick Actions'),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: actions.asMap().entries.map((entry) {
              final idx = entry.key;
              final (label, icon, color, route) = entry.value;
              return GlassCard(
                onTap: () => context.go(route),
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: color, size: 22),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              )
                  .animate(delay: Duration(milliseconds: 400 + idx * 70))
                  .scale(begin: const Offset(0.8, 0.8), curve: Curves.elasticOut)
                  .fade();
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildPendingLeaves(
      BuildContext context, WidgetRef ref, List<LeaveModel> pending) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Pending Approvals',
          actionLabel: 'See all',
          onAction: () => context.push('/leaves'),
        ),
        ...pending.take(2).map((leave) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: GlassCard(
                onTap: () => context.push('/leaves'),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: leave.typeColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.event_note_rounded,
                          color: leave.typeColor, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            leave.employeeName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '${leave.typeLabel} · ${leave.totalDays} days',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Review',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildRecentActivity(BuildContext context) {
    final activities = [
      (
        Icons.login_rounded,
        AppColors.success,
        'Clocked in at 9:02 AM',
        'Today'
      ),
      (
        Icons.event_note_rounded,
        AppColors.warning,
        'Leave request submitted',
        'Yesterday'
      ),
      (
        Icons.description_rounded,
        AppColors.info,
        'Performance review uploaded',
        'Jul 20'
      ),
      (
        Icons.check_circle_rounded,
        AppColors.success,
        'Leave approved by Sarah Chen',
        'Jul 18'
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Recent Activity'),
        ...activities.asMap().entries.map((entry) {
          final idx = entry.key;
          final (icon, color, title, time) = entry.value;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 16),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          )
              .animate(delay: Duration(milliseconds: 500 + idx * 60))
              .slideX(begin: 0.2, curve: Curves.easeOut)
              .fade();
        }),
        const SizedBox(height: 16),
      ],
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }
}
