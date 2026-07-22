import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../data/models/user_model.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  UserRole _selectedRole = UserRole.employee;

  final _roles = [
    (UserRole.admin, 'Administrator', Icons.admin_panel_settings_rounded,
        'Full system access', AppColors.error),
    (UserRole.hrManager, 'HR Manager', Icons.manage_accounts_rounded,
        'Manage HR operations', AppColors.accent),
    (UserRole.employee, 'Employee', Icons.person_rounded,
        'Personal workspace', AppColors.primary),
  ];

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final success = await ref.read(authProvider.notifier).login(
          _emailController.text.trim(),
          _passwordController.text.trim(),
          _selectedRole,
        );
    if (success && mounted) {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          // Background decorations
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -60,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.accent.withOpacity(0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: size.height * 0.07),

                  // Logo & Title
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.4),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.corporate_fare_rounded,
                            color: Colors.white,
                            size: 36,
                          ),
                        )
                            .animate()
                            .scale(
                              duration: 600.ms,
                              curve: Curves.elasticOut,
                            )
                            .fade(),
                        const SizedBox(height: 16),
                        const Text(
                          'HRMSuite',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        )
                            .animate(delay: 200.ms)
                            .slideY(begin: 0.3, curve: Curves.easeOut)
                            .fade(),
                        const SizedBox(height: 6),
                        const Text(
                          'Enterprise HR Management System',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                            .animate(delay: 300.ms)
                            .slideY(begin: 0.3, curve: Curves.easeOut)
                            .fade(),
                      ],
                    ),
                  ),

                  SizedBox(height: size.height * 0.05),

                  // Role Selection
                  const Text(
                    'Sign in as',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  )
                      .animate(delay: 350.ms)
                      .slideX(begin: -0.2, curve: Curves.easeOut)
                      .fade(),
                  const SizedBox(height: 12),

                  Column(
                    children: _roles.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final (role, label, icon, desc, color) = entry.value;
                      final isSelected = _selectedRole == role;

                      return GestureDetector(
                        onTap: () => setState(() => _selectedRole = role),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? color.withOpacity(0.12)
                                : AppColors.cardDark,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? color.withOpacity(0.5)
                                  : AppColors.glassBorder,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(icon, color: color, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected
                                            ? AppColors.textPrimary
                                            : AppColors.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      desc,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? color
                                        : AppColors.textMuted,
                                    width: 2,
                                  ),
                                  color: isSelected
                                      ? color
                                      : Colors.transparent,
                                ),
                                child: isSelected
                                    ? const Icon(Icons.check,
                                        color: Colors.white, size: 12)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      )
                          .animate(delay: Duration(milliseconds: 400 + idx * 80))
                          .slideX(begin: -0.2, curve: Curves.easeOut)
                          .fade();
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // Email Field
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      hintText: 'your@email.com',
                      prefixIcon: Icon(Icons.email_outlined,
                          color: AppColors.textMuted, size: 20),
                    ),
                  )
                      .animate(delay: 600.ms)
                      .slideY(begin: 0.3, curve: Curves.easeOut)
                      .fade(),

                  const SizedBox(height: 12),

                  // Password Field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: '••••••••',
                      prefixIcon: const Icon(Icons.lock_outline_rounded,
                          color: AppColors.textMuted, size: 20),
                      suffixIcon: GestureDetector(
                        onTap: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                        child: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                      ),
                    ),
                  )
                      .animate(delay: 700.ms)
                      .slideY(begin: 0.3, curve: Curves.easeOut)
                      .fade(),

                  const SizedBox(height: 6),

                  // Demo hint
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.infoBg.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppColors.info.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            color: AppColors.infoLight, size: 14),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Demo mode: select a role above and tap Sign In (any credentials work)',
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.infoLight),
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate(delay: 750.ms)
                      .fade(),

                  const SizedBox(height: 16),

                  // Login Button
                  CustomButton(
                    label: 'Sign In',
                    isLoading: authState.isLoading,
                    gradient: AppColors.primaryGradient,
                    onPressed: _handleLogin,
                    icon: Icons.login_rounded,
                  )
                      .animate(delay: 800.ms)
                      .slideY(begin: 0.3, curve: Curves.easeOut)
                      .fade(),

                  const SizedBox(height: 32),

                  // Footer
                  Center(
                    child: Text(
                      'HRMSuite v1.0 · Enterprise Edition',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ).animate(delay: 900.ms).fade(),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
