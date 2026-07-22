import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/attendance_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class AttendanceState {
  final List<AttendanceRecord> records;
  final bool isLoading;
  final bool isClockedIn;
  final DateTime? clockInTime;
  final String? error;

  const AttendanceState({
    this.records = const [],
    this.isLoading = false,
    this.isClockedIn = false,
    this.clockInTime,
    this.error,
  });

  int get presentCount =>
      records.where((r) => r.status == AttendanceStatus.present).length;
  int get absentCount =>
      records.where((r) => r.status == AttendanceStatus.absent).length;
  int get lateCount =>
      records.where((r) => r.status == AttendanceStatus.late).length;

  AttendanceState copyWith({
    List<AttendanceRecord>? records,
    bool? isLoading,
    bool? isClockedIn,
    DateTime? clockInTime,
    String? error,
  }) {
    return AttendanceState(
      records: records ?? this.records,
      isLoading: isLoading ?? this.isLoading,
      isClockedIn: isClockedIn ?? this.isClockedIn,
      clockInTime: clockInTime ?? this.clockInTime,
      error: error,
    );
  }
}

class AttendanceNotifier extends StateNotifier<AttendanceState> {
  AttendanceNotifier(String employeeId)
      : super(const AttendanceState()) {
    _load(employeeId);
  }

  Future<void> _load(String employeeId) async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 600));
    state = state.copyWith(
      records: generateMockAttendance(employeeId),
      isLoading: false,
    );
  }

  Future<void> clockIn() async {
    state = state.copyWith(isClockedIn: true, clockInTime: DateTime.now());
  }

  Future<void> clockOut() async {
    state = state.copyWith(isClockedIn: false, clockInTime: null);
  }
}

final attendanceProvider =
    StateNotifierProvider<AttendanceNotifier, AttendanceState>((ref) {
  final user = ref.watch(currentUserProvider);
  return AttendanceNotifier(user?.id ?? 'emp_001');
});
