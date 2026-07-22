import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

enum UserRole { admin, hrManager, employee }

extension UserRoleExt on UserRole {
  String get value {
    switch (this) {
      case UserRole.admin:
        return AppConstants.roleAdmin;
      case UserRole.hrManager:
        return AppConstants.roleHR;
      case UserRole.employee:
        return AppConstants.roleEmployee;
    }
  }

  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Administrator';
      case UserRole.hrManager:
        return 'HR Manager';
      case UserRole.employee:
        return 'Employee';
    }
  }

  Color get color {
    switch (this) {
      case UserRole.admin:
        return AppColors.error;
      case UserRole.hrManager:
        return AppColors.accent;
      case UserRole.employee:
        return AppColors.primary;
    }
  }

  IconData get icon {
    switch (this) {
      case UserRole.admin:
        return Icons.admin_panel_settings_rounded;
      case UserRole.hrManager:
        return Icons.manage_accounts_rounded;
      case UserRole.employee:
        return Icons.person_rounded;
    }
  }

  bool get canApproveLeaves =>
      this == UserRole.admin || this == UserRole.hrManager;
  bool get canManageEmployees => this == UserRole.admin;
  bool get canViewAllAttendance =>
      this == UserRole.admin || this == UserRole.hrManager;
  bool get canAccessPayroll => this == UserRole.admin;
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String department;
  final String designation;
  final String? avatarUrl;
  final String phone;
  final DateTime joinedDate;
  final bool isActive;
  final String employeeId;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    required this.designation,
    this.avatarUrl,
    required this.phone,
    required this.joinedDate,
    required this.isActive,
    required this.employeeId,
  });

  UserRole get userRole {
    switch (role) {
      case AppConstants.roleAdmin:
        return UserRole.admin;
      case AppConstants.roleHR:
        return UserRole.hrManager;
      default:
        return UserRole.employee;
    }
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? department,
    String? designation,
    String? avatarUrl,
    String? phone,
    DateTime? joinedDate,
    bool? isActive,
    String? employeeId,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      department: department ?? this.department,
      designation: designation ?? this.designation,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      phone: phone ?? this.phone,
      joinedDate: joinedDate ?? this.joinedDate,
      isActive: isActive ?? this.isActive,
      employeeId: employeeId ?? this.employeeId,
    );
  }
}

// Mock user accounts for demo
class MockUsers {
  static final admin = UserModel(
    id: 'usr_001',
    name: 'Alex Thompson',
    email: 'alex.thompson@hrmsuite.com',
    role: AppConstants.roleAdmin,
    department: 'Management',
    designation: 'CEO & Founder',
    phone: '+1 (555) 000-0001',
    joinedDate: DateTime(2020, 1, 15),
    isActive: true,
    employeeId: 'EMP-001',
  );

  static final hrManager = UserModel(
    id: 'usr_002',
    name: 'Sarah Chen',
    email: 'sarah.chen@hrmsuite.com',
    role: AppConstants.roleHR,
    department: 'Human Resources',
    designation: 'HR Manager',
    phone: '+1 (555) 000-0002',
    joinedDate: DateTime(2021, 3, 22),
    isActive: true,
    employeeId: 'EMP-002',
  );

  static final employee = UserModel(
    id: 'usr_003',
    name: 'Marcus Johnson',
    email: 'marcus.johnson@hrmsuite.com',
    role: AppConstants.roleEmployee,
    department: 'Engineering',
    designation: 'Senior Flutter Developer',
    phone: '+1 (555) 000-0003',
    joinedDate: DateTime(2022, 6, 10),
    isActive: true,
    employeeId: 'EMP-042',
  );
}
