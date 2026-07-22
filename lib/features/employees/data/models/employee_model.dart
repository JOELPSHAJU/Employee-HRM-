import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

enum EmployeeStatus { active, inactive, onLeave }

class EmployeeModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String department;
  final String designation;
  final String role;
  final String? avatarUrl;
  final DateTime joinedDate;
  final EmployeeStatus status;
  final String employeeId;
  final String? managerId;
  final String location;
  final double salary;
  final int leaveBalance;
  final int sickLeaveBalance;
  final String bloodGroup;
  final String address;

  EmployeeModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.department,
    required this.designation,
    required this.role,
    this.avatarUrl,
    required this.joinedDate,
    required this.status,
    required this.employeeId,
    this.managerId,
    required this.location,
    required this.salary,
    required this.leaveBalance,
    required this.sickLeaveBalance,
    required this.bloodGroup,
    required this.address,
  });

  Color get statusColor {
    switch (status) {
      case EmployeeStatus.active:
        return AppColors.success;
      case EmployeeStatus.inactive:
        return AppColors.error;
      case EmployeeStatus.onLeave:
        return AppColors.warning;
    }
  }

  String get statusLabel {
    switch (status) {
      case EmployeeStatus.active:
        return 'Active';
      case EmployeeStatus.inactive:
        return 'Inactive';
      case EmployeeStatus.onLeave:
        return 'On Leave';
    }
  }

  Color get departmentColor {
    switch (department.toLowerCase()) {
      case 'engineering':
        return AppColors.engineering;
      case 'design':
        return AppColors.design;
      case 'marketing':
        return AppColors.marketing;
      case 'human resources':
        return AppColors.hr;
      case 'finance':
        return AppColors.finance;
      case 'sales':
        return AppColors.sales;
      default:
        return AppColors.primary;
    }
  }

  EmployeeModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? department,
    String? designation,
    String? role,
    String? avatarUrl,
    DateTime? joinedDate,
    EmployeeStatus? status,
    String? employeeId,
    String? managerId,
    String? location,
    double? salary,
    int? leaveBalance,
    int? sickLeaveBalance,
    String? bloodGroup,
    String? address,
  }) {
    return EmployeeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      designation: designation ?? this.designation,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      joinedDate: joinedDate ?? this.joinedDate,
      status: status ?? this.status,
      employeeId: employeeId ?? this.employeeId,
      managerId: managerId ?? this.managerId,
      location: location ?? this.location,
      salary: salary ?? this.salary,
      leaveBalance: leaveBalance ?? this.leaveBalance,
      sickLeaveBalance: sickLeaveBalance ?? this.sickLeaveBalance,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      address: address ?? this.address,
    );
  }
}

// Mock employee data
final mockEmployees = [
  EmployeeModel(
    id: 'emp_001',
    name: 'Alex Thompson',
    email: 'alex.thompson@hrmsuite.com',
    phone: '+1 (555) 000-0001',
    department: 'Management',
    designation: 'CEO & Founder',
    role: 'admin',
    joinedDate: DateTime(2020, 1, 15),
    status: EmployeeStatus.active,
    employeeId: 'EMP-001',
    location: 'New York, USA',
    salary: 180000,
    leaveBalance: 24,
    sickLeaveBalance: 12,
    bloodGroup: 'O+',
    address: '123 Executive Ave, Manhattan, NY 10001',
  ),
  EmployeeModel(
    id: 'emp_002',
    name: 'Sarah Chen',
    email: 'sarah.chen@hrmsuite.com',
    phone: '+1 (555) 000-0002',
    department: 'Human Resources',
    designation: 'HR Manager',
    role: 'hr_manager',
    joinedDate: DateTime(2021, 3, 22),
    status: EmployeeStatus.active,
    employeeId: 'EMP-002',
    managerId: 'emp_001',
    location: 'San Francisco, USA',
    salary: 120000,
    leaveBalance: 18,
    sickLeaveBalance: 10,
    bloodGroup: 'A+',
    address: '456 HR Boulevard, SF, CA 94102',
  ),
  EmployeeModel(
    id: 'emp_003',
    name: 'Marcus Johnson',
    email: 'marcus.j@hrmsuite.com',
    phone: '+1 (555) 000-0003',
    department: 'Engineering',
    designation: 'Senior Flutter Developer',
    role: 'employee',
    joinedDate: DateTime(2022, 6, 10),
    status: EmployeeStatus.active,
    employeeId: 'EMP-042',
    managerId: 'emp_005',
    location: 'Austin, USA',
    salary: 95000,
    leaveBalance: 15,
    sickLeaveBalance: 8,
    bloodGroup: 'B+',
    address: '789 Tech Street, Austin, TX 78701',
  ),
  EmployeeModel(
    id: 'emp_004',
    name: 'Priya Patel',
    email: 'priya.patel@hrmsuite.com',
    phone: '+1 (555) 000-0004',
    department: 'Design',
    designation: 'Lead UI/UX Designer',
    role: 'employee',
    joinedDate: DateTime(2021, 9, 5),
    status: EmployeeStatus.onLeave,
    employeeId: 'EMP-018',
    managerId: 'emp_001',
    location: 'Los Angeles, USA',
    salary: 90000,
    leaveBalance: 12,
    sickLeaveBalance: 9,
    bloodGroup: 'AB+',
    address: '321 Design Lane, LA, CA 90001',
  ),
  EmployeeModel(
    id: 'emp_005',
    name: 'James Wilson',
    email: 'james.w@hrmsuite.com',
    phone: '+1 (555) 000-0005',
    department: 'Engineering',
    designation: 'Engineering Manager',
    role: 'employee',
    joinedDate: DateTime(2020, 11, 20),
    status: EmployeeStatus.active,
    employeeId: 'EMP-008',
    managerId: 'emp_001',
    location: 'Seattle, USA',
    salary: 140000,
    leaveBalance: 20,
    sickLeaveBalance: 12,
    bloodGroup: 'O-',
    address: '654 Code Ave, Seattle, WA 98101',
  ),
  EmployeeModel(
    id: 'emp_006',
    name: 'Emily Rodriguez',
    email: 'emily.r@hrmsuite.com',
    phone: '+1 (555) 000-0006',
    department: 'Marketing',
    designation: 'Marketing Director',
    role: 'employee',
    joinedDate: DateTime(2021, 5, 15),
    status: EmployeeStatus.active,
    employeeId: 'EMP-012',
    managerId: 'emp_001',
    location: 'Chicago, USA',
    salary: 110000,
    leaveBalance: 16,
    sickLeaveBalance: 10,
    bloodGroup: 'A-',
    address: '987 Market Street, Chicago, IL 60601',
  ),
  EmployeeModel(
    id: 'emp_007',
    name: 'David Kim',
    email: 'david.k@hrmsuite.com',
    phone: '+1 (555) 000-0007',
    department: 'Finance',
    designation: 'Financial Analyst',
    role: 'employee',
    joinedDate: DateTime(2023, 1, 9),
    status: EmployeeStatus.active,
    employeeId: 'EMP-055',
    managerId: 'emp_001',
    location: 'Boston, USA',
    salary: 80000,
    leaveBalance: 10,
    sickLeaveBalance: 6,
    bloodGroup: 'B-',
    address: '147 Finance Row, Boston, MA 02101',
  ),
  EmployeeModel(
    id: 'emp_008',
    name: 'Aisha Mohammed',
    email: 'aisha.m@hrmsuite.com',
    phone: '+1 (555) 000-0008',
    department: 'Sales',
    designation: 'Sales Executive',
    role: 'employee',
    joinedDate: DateTime(2022, 8, 22),
    status: EmployeeStatus.inactive,
    employeeId: 'EMP-037',
    managerId: 'emp_006',
    location: 'Miami, USA',
    salary: 75000,
    leaveBalance: 8,
    sickLeaveBalance: 7,
    bloodGroup: 'AB-',
    address: '258 Sales Blvd, Miami, FL 33101',
  ),
];
