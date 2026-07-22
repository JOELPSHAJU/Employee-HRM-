import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/avatar_widget.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final role = ref.watch(userRoleProvider);

    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        title: const Text('My Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Profile header
          Center(
            child: Column(
              children: [
                AvatarWidget(name: user.name, size: 88),
                const SizedBox(height: 12),
                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.designation,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: role.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: role.color.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(role.icon, color: role.color, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        role.displayName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: role.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().scale(curve: Curves.elasticOut).fade(),

          const SizedBox(height: 24),

          // Quick info
          Row(
            children: [
              Expanded(
                child: GlassCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      const Icon(Icons.badge_outlined,
                          color: AppColors.primaryLight, size: 20),
                      const SizedBox(height: 6),
                      Text(
                        user.employeeId,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Text(
                        'Employee ID',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GlassCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      const Icon(Icons.business_outlined,
                          color: AppColors.accent, size: 20),
                      const SizedBox(height: 6),
                      Text(
                        user.department,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Text(
                        'Department',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GlassCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          color: AppColors.success, size: 20),
                      const SizedBox(height: 6),
                      Text(
                        '${DateTime.now().year - user.joinedDate.year}yr',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Text(
                        'Tenure',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ).animate(delay: 100.ms).slideY(begin: 0.2).fade(),

          const SizedBox(height: 20),

          _buildSection('Contact', [
            _ProfileRow(Icons.email_outlined, 'Email', user.email),
            _ProfileRow(Icons.phone_outlined, 'Phone', user.phone),
          ]),

          const SizedBox(height: 12),

          _buildSection('Employment', [
            _ProfileRow(Icons.work_outline_rounded, 'Designation',
                user.designation),
            _ProfileRow(Icons.calendar_today_outlined, 'Joined',
                AppUtils.formatDate(user.joinedDate)),
          ]),

          const SizedBox(height: 24),

          // Settings section
          GlassCard(
            padding: const EdgeInsets.all(0),
            child: Column(
              children: [
                _settingsTile(
                  Icons.notifications_outlined,
                  'Notifications',
                  'Manage alerts',
                  () {},
                ),
                const Divider(height: 1),
                _settingsTile(
                  Icons.security_outlined,
                  'Security',
                  'Password & 2FA',
                  () {},
                ),
                const Divider(height: 1),
                _settingsTile(
                  Icons.help_outline_rounded,
                  'Help & Support',
                  'FAQs and contact',
                  () {},
                ),
                const Divider(height: 1),
                _settingsTile(
                  Icons.info_outline_rounded,
                  'About',
                  'HRMSuite v1.0',
                  () {},
                ),
              ],
            ),
          ).animate(delay: 300.ms).slideY(begin: 0.2).fade(),

          const SizedBox(height: 16),

          // Logout
          CustomButton(
            label: 'Sign Out',
            isOutlined: true,
            icon: Icons.logout_rounded,
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              context.go('/login');
            },
          ).animate(delay: 400.ms).slideY(begin: 0.2).fade(),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<_ProfileRow> rows) {
    return GlassCard(
      padding: const EdgeInsets.all(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.5,
              ),
            ),
          ),
          ...rows.asMap().entries.map((e) => Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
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
                              fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                        Text(
                          e.value.value,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (e.key < rows.length - 1) const Divider(height: 1),
                ],
              )),
        ],
      ),
    ).animate(delay: 200.ms).slideY(begin: 0.2).fade();
  }

  Widget _settingsTile(
      IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.textSecondary, size: 20),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style:
            const TextStyle(fontSize: 11, color: AppColors.textMuted),
      ),
      trailing: const Icon(Icons.chevron_right_rounded,
          color: AppColors.textMuted, size: 18),
    );
  }
}

class _ProfileRow {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileRow(this.icon, this.label, this.value);
}
