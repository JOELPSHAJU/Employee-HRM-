import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/leave_model.dart';
import '../providers/leave_provider.dart';

class ApplyLeaveScreen extends ConsumerStatefulWidget {
  const ApplyLeaveScreen({super.key});

  @override
  ConsumerState<ApplyLeaveScreen> createState() => _ApplyLeaveScreenState();
}

class _ApplyLeaveScreenState extends ConsumerState<ApplyLeaveScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  LeaveType _selectedType = LeaveType.annual;
  DateTime _startDate = DateTime.now().add(const Duration(days: 1));
  DateTime _endDate = DateTime.now().add(const Duration(days: 3));

  final _leaveTypes = [
    (LeaveType.annual, 'Annual Leave', Icons.beach_access_rounded,
        AppColors.primary),
    (LeaveType.sick, 'Sick Leave', Icons.local_hospital_rounded,
        AppColors.error),
    (LeaveType.casual, 'Casual Leave', Icons.coffee_rounded,
        AppColors.info),
    (LeaveType.maternityPaternity, 'Maternity/Paternity',
        Icons.child_care_rounded, AppColors.design),
    (LeaveType.emergency, 'Emergency Leave', Icons.warning_rounded,
        AppColors.warning),
    (LeaveType.unpaid, 'Unpaid Leave', Icons.money_off_rounded,
        AppColors.textMuted),
  ];

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  int get _totalDays => _endDate.difference(_startDate).inDays + 1;

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            surface: AppColors.cardDark,
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 1));
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    await ref.read(leaveProvider.notifier).applyLeave(
          employeeId: user.id,
          employeeName: user.name,
          type: _selectedType,
          startDate: _startDate,
          endDate: _endDate,
          reason: _reasonController.text.trim(),
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Leave request submitted successfully'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final leaveState = ref.watch(leaveProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        title: const Text('Apply for Leave'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Leave type selector
            const Text(
              'Leave Type',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ).animate().slideX(begin: -0.2).fade(),

            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: _leaveTypes.asMap().entries.map((e) {
                final idx = e.key;
                final (type, label, icon, color) = e.value;
                final isSelected = _selectedType == type;

                return GestureDetector(
                  onTap: () => setState(() => _selectedType = type),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? color.withOpacity(0.15)
                          : AppColors.cardDark,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? color.withOpacity(0.5)
                            : AppColors.glassBorder,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(icon,
                            color: isSelected ? color : AppColors.textMuted,
                            size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? color
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                    .animate(delay: Duration(milliseconds: idx * 50))
                    .scale(begin: const Offset(0.9, 0.9))
                    .fade();
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Date selection
            const Text(
              'Date Range',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ).animate(delay: 200.ms).fade(),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: GlassCard(
                    onTap: () => _pickDate(true),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'From',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded,
                                color: AppColors.primaryLight, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              AppUtils.formatDate(_startDate),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.arrow_forward_rounded,
                      color: AppColors.textMuted, size: 18),
                ),
                Expanded(
                  child: GlassCard(
                    onTap: () => _pickDate(false),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'To',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded,
                                color: AppColors.primaryLight, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              AppUtils.formatDate(_endDate),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ).animate(delay: 250.ms).slideY(begin: 0.2).fade(),

            const SizedBox(height: 12),

            // Duration summary
            GlassCard(
              backgroundColor: AppColors.primary.withOpacity(0.08),
              borderColor: AppColors.primary.withOpacity(0.3),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: AppColors.primaryLight, size: 18),
                  const SizedBox(width: 10),
                  Text(
                    'Total: $_totalDays working day${_totalDays > 1 ? 's' : ''}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryLight,
                    ),
                  ),
                ],
              ),
            ).animate(delay: 300.ms).fade(),

            const SizedBox(height: 20),

            // Reason
            const Text(
              'Reason',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ).animate(delay: 350.ms).fade(),
            const SizedBox(height: 10),

            TextFormField(
              controller: _reasonController,
              maxLines: 4,
              maxLength: 300,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText:
                    'Describe the reason for your leave request...',
                alignLabelWithHint: true,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Please provide a reason';
                }
                if (v.trim().length < 10) {
                  return 'Reason must be at least 10 characters';
                }
                return null;
              },
            ).animate(delay: 400.ms).slideY(begin: 0.2).fade(),

            const SizedBox(height: 24),

            CustomButton(
              label: 'Submit Leave Request',
              gradient: AppColors.primaryGradient,
              isLoading: leaveState.isSubmitting,
              onPressed: _submit,
              icon: Icons.send_rounded,
            ).animate(delay: 500.ms).slideY(begin: 0.2).fade(),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
