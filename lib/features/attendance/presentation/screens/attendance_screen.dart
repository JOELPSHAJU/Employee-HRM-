import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../data/models/attendance_model.dart';
import '../providers/attendance_provider.dart';

class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(attendanceProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        title: const Text('Attendance'),
        leading: context.canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded),
                onPressed: () => context.pop(),
              )
            : null,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: () {},
              child: const Text('Export',
                  style: TextStyle(color: AppColors.primaryLight)),
            ),
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : CustomScrollView(
              slivers: [
                // Monthly summary
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: _buildMonthlySummary(state),
                  ),
                ),

                // Clock In/Out
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildClockWidget(context, ref, state),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // Calendar
                SliverToBoxAdapter(
                  child: const SectionHeader(title: 'Monthly Calendar'),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildCalendar(state.records),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // Record list
                SliverToBoxAdapter(
                  child: const SectionHeader(title: 'Attendance Log'),
                ),

                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final records = state.records.reversed.toList();
                      return _buildRecordTile(records[i], i);
                    },
                    childCount: state.records.length,
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
    );
  }

  Widget _buildMonthlySummary(AttendanceState state) {
    return Row(
      children: [
        _buildSummaryCard(
            '${state.presentCount}', 'Present', AppColors.present),
        const SizedBox(width: 10),
        _buildSummaryCard(
            '${state.lateCount}', 'Late', AppColors.late),
        const SizedBox(width: 10),
        _buildSummaryCard(
            '${state.absentCount}', 'Absent', AppColors.absent),
        const SizedBox(width: 10),
        _buildSummaryCard(
            '${state.records.where((r) => r.status == AttendanceStatus.halfDay).length}',
            'Half Day',
            AppColors.halfDay),
      ],
    );
  }

  Widget _buildSummaryCard(String value, String label, Color color) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        borderColor: color.withOpacity(0.3),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClockWidget(
      BuildContext context, WidgetRef ref, AttendanceState state) {
    final now = DateTime.now();

    return GradientCard(
      gradient: state.isClockedIn
          ? AppColors.successGradient
          : AppColors.primaryGradient,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            DateFormat('HH:mm').format(now),
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -2,
            ),
          ),
          Text(
            DateFormat('EEEE, MMMM d').format(now),
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          if (state.isClockedIn && state.clockInTime != null)
            Text(
              'Clocked in at ${DateFormat('HH:mm').format(state.clockInTime!)}',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.9), fontSize: 13),
            ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () async {
                  if (state.isClockedIn) {
                    await ref.read(attendanceProvider.notifier).clockOut();
                  } else {
                    await ref.read(attendanceProvider.notifier).clockIn();
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        state.isClockedIn
                            ? Icons.logout_rounded
                            : Icons.login_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        state.isClockedIn ? 'Clock Out' : 'Clock In',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar(List<AttendanceRecord> records) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final firstDay = DateTime(now.year, now.month, 1);
    final startWeekday = firstDay.weekday % 7;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Day headers
          Row(
            children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                .map((d) => Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),

          // Calendar grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemCount: startWeekday + daysInMonth,
            itemBuilder: (context, idx) {
              if (idx < startWeekday) return const SizedBox.shrink();

              final day = idx - startWeekday + 1;
              final date = DateTime(now.year, now.month, day);

              AttendanceRecord? record;
              try {
                record = records.firstWhere((r) => AppUtils.isSameDay(r.date, date));
              } catch (_) {}

              final isToday = AppUtils.isSameDay(date, now);
              final isFuture = date.isAfter(now);

              return Container(
                decoration: BoxDecoration(
                  color: isToday
                      ? AppColors.primary
                      : record != null
                          ? record.statusColor.withOpacity(0.2)
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: isToday
                      ? Border.all(color: AppColors.primary, width: 2)
                      : null,
                ),
                child: Center(
                  child: Text(
                    '$day',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                          isToday ? FontWeight.w700 : FontWeight.w500,
                      color: isToday
                          ? Colors.white
                          : isFuture
                              ? AppColors.textMuted
                              : record?.statusColor ??
                                  AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 12),
          // Legend
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _legendItem('Present', AppColors.present),
              _legendItem('Late', AppColors.late),
              _legendItem('Absent', AppColors.absent),
              _legendItem('Half Day', AppColors.halfDay),
              _legendItem('Weekend', AppColors.weekend),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color.withOpacity(0.8),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _buildRecordTile(AttendanceRecord record, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        borderColor: record.status == AttendanceStatus.weekend
            ? AppColors.glassBorder
            : record.statusColor.withOpacity(0.3),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: record.statusColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _statusIcon(record.status),
                color: record.statusColor,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEEE, MMM d').format(record.date),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (record.checkIn != null)
                    Text(
                      'In: ${AppUtils.formatTime(record.checkIn!)}  ${record.checkOut != null ? "Out: ${AppUtils.formatTime(record.checkOut!)}" : ""}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: record.statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    record.statusLabel,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: record.statusColor,
                    ),
                  ),
                ),
                if (record.checkIn != null && record.checkOut != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      record.workedHoursStr,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      )
          .animate(delay: Duration(milliseconds: index * 30))
          .slideX(begin: 0.1, curve: Curves.easeOut)
          .fade(),
    );
  }

  IconData _statusIcon(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return Icons.check_circle_rounded;
      case AttendanceStatus.absent:
        return Icons.cancel_rounded;
      case AttendanceStatus.late:
        return Icons.schedule_rounded;
      case AttendanceStatus.halfDay:
        return Icons.timelapse_rounded;
      case AttendanceStatus.holiday:
        return Icons.celebration_rounded;
      case AttendanceStatus.weekend:
        return Icons.weekend_rounded;
    }
  }
}
