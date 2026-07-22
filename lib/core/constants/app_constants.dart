class AppConstants {
  AppConstants._();

  static const String appName = 'HRMSuite';
  static const String appVersion = '1.0.0';

  // Storage Keys
  static const String keyAuthToken = 'auth_token';
  static const String keyUserId = 'user_id';
  static const String keyUserRole = 'user_role';
  static const String keyThemeMode = 'theme_mode';
  static const String keyOnboarded = 'onboarded';

  // Roles
  static const String roleAdmin = 'admin';
  static const String roleHR = 'hr_manager';
  static const String roleEmployee = 'employee';

  // Leave Types
  static const List<String> leaveTypes = [
    'Annual Leave',
    'Sick Leave',
    'Casual Leave',
    'Maternity/Paternity Leave',
    'Emergency Leave',
    'Unpaid Leave',
  ];

  // Departments
  static const List<String> departments = [
    'Engineering',
    'Design',
    'Marketing',
    'Human Resources',
    'Finance',
    'Sales',
    'Operations',
    'Legal',
  ];

  // Document Categories
  static const List<String> documentCategories = [
    'Employment Contract',
    'Payslip',
    'ID Documents',
    'Certificates',
    'Performance Review',
    'Offer Letter',
    'Tax Documents',
    'Other',
  ];

  // Animation Durations
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animNormal = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 600);

  // Pagination
  static const int pageSize = 20;

  // Date Formats
  static const String dateFormatDisplay = 'dd MMM yyyy';
  static const String dateFormatApi = 'yyyy-MM-dd';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd MMM yyyy, HH:mm';
  static const String monthYear = 'MMMM yyyy';
}
