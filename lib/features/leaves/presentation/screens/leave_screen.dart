import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/leave_model.dart';
import '../providers/leave_provider.dart';

class LeaveScreen extends ConsumerStatefulWidget {
  const LeaveScreen({super.key});

  @override
  ConsumerState<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends ConsumerState<LeaveScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(userRoleProvider);
    final myLeaves = ref.watch(myLeavesProvider);
    final allLeaves = ref.watch(leaveProvider).leaves;
    final pendingLeaves = ref.watch(pendingLeavesProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        title: const Text('Leave Management'),
        leading: context.canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded),
                onPressed: () => context.pop(),
              )
            : null,
        bottom: role.canApproveLeaves
            ? TabBar(
                controller: _tabController,
                labelColor: AppColors.primaryLight,
                unselectedLabelColor: AppColors.textMuted,
                indicatorColor: AppColors.primary,
                tabs: [
                  const Tab(text: 'My Leaves'),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('All Requests'),
                        if (pendingLeaves.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppColors.warning,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${pendingLeaves.length}',
                              style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              )
            : null,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/leaves/apply'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Apply Leave'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: role.canApproveLeaves
          ? TabBarView(
              controller: _tabController,
              children: [
                _buildLeaveList(context, ref, myLeaves, role),
                _buildLeaveList(context, ref, allLeaves, role, showAll: true),
              ],
            )
          : _buildLeaveList(context, ref, myLeaves, role),
    );
  }

  Widget _buildLeaveList(BuildContext context, WidgetRef ref,
      List<LeaveModel> leaves, UserRole role,
      {bool showAll = false}) {
    if (leaves.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.beach_access_rounded,
                size: 64, color: AppColors.textMuted),
            const SizedBox(height: 12),
            const Text(
              'No leave requests',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary),
            ),
            const Text(
              'Tap + to apply for leave',
              style:
                  TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      itemCount: leaves.length,
      itemBuilder: (context, i) {
        final leave = leaves[i];
        return _LeaveCard(
          leave: leave,
          showActions: showAll && role.canApproveLeaves &&
              leave.status == LeaveStatus.pending,
          index: i,
          onApprove: () async {
            final user = ref.read(currentUserProvider);
            await ref.read(leaveProvider.notifier).reviewLeave(
                  leaveId: leave.id,
                  status: LeaveStatus.approved,
                  reviewedBy: user?.name ?? 'HR',
                  comment: 'Approved.',
                );
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Leave approved ✓'),
                  backgroundColor: AppColors.success,
                ),
              );
            }
          },
          onReject: () async {
            final comment = await _showRejectDialog(context);
            if (comment != null) {
              final user = ref.read(currentUserProvider);
              await ref.read(leaveProvider.notifier).reviewLeave(
                    leaveId: leave.id,
                    status: LeaveStatus.rejected,
                    reviewedBy: user?.name ?? 'HR',
                    comment: comment,
                  );
            }
          },
          onCancel: () async {
            await ref.read(leaveProvider.notifier).cancelLeave(leave.id);
          },
        );
      },
    );
  }

  Future<String?> _showRejectDialog(BuildContext context) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Leave'),
        content: TextFormField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Reason for rejection...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }
}

class _LeaveCard extends StatelessWidget {
  final LeaveModel leave;
  final bool showActions;
  final int index;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onCancel;

  const _LeaveCard({
    required this.leave,
    required this.index,
    this.showActions = false,
    this.onApprove,
    this.onReject,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      borderColor: leave.statusColor.withOpacity(0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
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
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      leave.typeLabel,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      leave.employeeName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: leave.statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: leave.statusColor.withOpacity(0.3)),
                ),
                child: Text(
                  leave.statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: leave.statusColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // Date range
          Row(
            children: [
              const Icon(Icons.date_range_rounded,
                  color: AppColors.textMuted, size: 14),
              const SizedBox(width: 6),
              Text(
                '${AppUtils.formatDate(leave.startDate)} → ${AppUtils.formatDate(leave.endDate)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${leave.totalDays} day${leave.totalDays > 1 ? 's' : ''}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryLight,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Reason
          Text(
            leave.reason,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          // Review comment
          if (leave.reviewComment != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: leave.statusColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.comment_outlined,
                      size: 12, color: leave.statusColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${leave.reviewedBy}: ${leave.reviewComment}',
                      style: TextStyle(
                        fontSize: 11,
                        color: leave.statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Action buttons
          if (showActions) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text('Reject', style: TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onApprove,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text('Approve',
                        style: TextStyle(fontSize: 13, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],

          // Cancel for pending own leaves
          if (!showActions && leave.status == LeaveStatus.pending) ...[
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: onCancel,
              icon: const Icon(Icons.cancel_outlined, size: 14),
              label: const Text('Cancel Request'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textMuted,
                padding: EdgeInsets.zero,
              ),
            ),
          ],
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: index * 60))
        .slideY(begin: 0.2, curve: Curves.easeOut)
        .fade();
  }
}
