import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/avatar_widget.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../providers/employee_provider.dart';

class EmployeeDetailScreen extends ConsumerWidget {
  final String employeeId;

  const EmployeeDetailScreen({super.key, required this.employeeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employee = ref.watch(employeeByIdProvider(employeeId));

    if (employee == null) {
      return Scaffold(
        backgroundColor: AppColors.backgroundDark,
        appBar: AppBar(title: const Text('Employee')),
        body: const Center(
          child: Text('Employee not found',
              style: TextStyle(color: AppColors.textMuted)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: CustomScrollView(
        slivers: [
          // App bar with hero avatar
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.surfaceDark,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.more_vert_rounded),
                onPressed: () {},
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F0F28), Color(0xFF1A1A35)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 60),
                    AvatarWidget(name: employee.name, size: 88),
                    const SizedBox(height: 12),
                    Text(
                      employee.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      employee.designation,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: employee.departmentColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color:
                                    employee.departmentColor.withOpacity(0.3)),
                          ),
                          child: Text(
                            employee.department,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: employee.departmentColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: employee.statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: employee.statusColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                employee.statusLabel,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: employee.statusColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Leave balance cards
                _buildLeaveBalances(employee),
                const SizedBox(height: 20),

                // Contact info
                _buildInfoSection(
                  'Contact Information',
                  [
                    _InfoRow(
                        Icons.email_outlined, 'Email', employee.email),
                    _InfoRow(
                        Icons.phone_outlined, 'Phone', employee.phone),
                    _InfoRow(Icons.location_on_outlined, 'Location',
                        employee.location),
                    _InfoRow(Icons.home_outlined, 'Address',
                        employee.address),
                  ],
                ),
                const SizedBox(height: 16),

                // Employment info
                _buildInfoSection(
                  'Employment Details',
                  [
                    _InfoRow(Icons.badge_outlined, 'Employee ID',
                        employee.employeeId),
                    _InfoRow(Icons.calendar_today_outlined, 'Joined Date',
                        AppUtils.formatDate(employee.joinedDate)),
                    _InfoRow(Icons.work_outline_rounded, 'Role',
                        AppUtils.getRoleDisplayName(employee.role)),
                    _InfoRow(Icons.attach_money_rounded, 'Annual Salary',
                        '\$${NumberFormat('#,##0').format(employee.salary)}'),
                  ],
                ),
                const SizedBox(height: 16),

                // Personal info
                _buildInfoSection(
                  'Personal Information',
                  [
                    _InfoRow(Icons.bloodtype_outlined, 'Blood Group',
                        employee.bloodGroup),
                    _InfoRow(Icons.work_history_rounded, 'Years at Company',
                        '${DateTime.now().year - employee.joinedDate.year} years'),
                  ],
                ),

                const SizedBox(height: 80),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveBalances(employee) {
    return Row(
      children: [
        Expanded(
          child: GradientCard(
            gradient: AppColors.primaryGradient,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Icon(Icons.beach_access_rounded,
                    color: Colors.white, size: 24),
                const SizedBox(height: 8),
                Text(
                  '${employee.leaveBalance}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'Annual Leave',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ).animate().slideY(begin: 0.2).fade(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GradientCard(
            gradient: const LinearGradient(
              colors: [Color(0xFF059669), Color(0xFF10B981)],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Icon(Icons.local_hospital_rounded,
                    color: Colors.white, size: 24),
                const SizedBox(height: 8),
                Text(
                  '${employee.sickLeaveBalance}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'Sick Leave',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ).animate(delay: 100.ms).slideY(begin: 0.2).fade(),
        ),
      ],
    );
  }

  Widget _buildInfoSection(String title, List<_InfoRow> rows) {
    return GlassCard(
      padding: const EdgeInsets.all(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const Divider(height: 1),
          ...rows.asMap().entries.map((e) {
            return Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Icon(e.value.icon,
                          color: AppColors.textMuted, size: 16),
                      const SizedBox(width: 10),
                      Text(
                        e.value.label,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          e.value.value,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (e.key < rows.length - 1) const Divider(height: 1),
              ],
            );
          }),
        ],
      ),
    ).animate().slideY(begin: 0.2).fade();
  }
}

class _InfoRow {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(this.icon, this.label, this.value);
}
