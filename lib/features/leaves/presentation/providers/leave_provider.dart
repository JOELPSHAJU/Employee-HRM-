import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/leave_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class LeaveState {
  final List<LeaveModel> leaves;
  final bool isLoading;
  final bool isSubmitting;
  final String? error;

  const LeaveState({
    this.leaves = const [],
    this.isLoading = false,
    this.isSubmitting = false,
    this.error,
  });

  List<LeaveModel> getForEmployee(String employeeId) =>
      leaves.where((l) => l.employeeId == employeeId).toList();

  List<LeaveModel> get pendingLeaves =>
      leaves.where((l) => l.status == LeaveStatus.pending).toList();

  LeaveState copyWith({
    List<LeaveModel>? leaves,
    bool? isLoading,
    bool? isSubmitting,
    String? error,
  }) {
    return LeaveState(
      leaves: leaves ?? this.leaves,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
    );
  }
}

class LeaveNotifier extends StateNotifier<LeaveState> {
  LeaveNotifier() : super(const LeaveState()) {
    _load();
  }

  Future<void> _load() async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 700));
    state = state.copyWith(leaves: List.from(mockLeaves), isLoading: false);
  }

  Future<void> applyLeave({
    required String employeeId,
    required String employeeName,
    required LeaveType type,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    state = state.copyWith(isSubmitting: true);
    await Future.delayed(const Duration(milliseconds: 1000));

    final newLeave = LeaveModel(
      id: 'lv_${DateTime.now().millisecondsSinceEpoch}',
      employeeId: employeeId,
      employeeName: employeeName,
      type: type,
      startDate: startDate,
      endDate: endDate,
      reason: reason,
      status: LeaveStatus.pending,
      appliedAt: DateTime.now(),
    );

    state = state.copyWith(
      leaves: [...state.leaves, newLeave],
      isSubmitting: false,
    );
  }

  Future<void> reviewLeave({
    required String leaveId,
    required LeaveStatus status,
    required String reviewedBy,
    String? comment,
  }) async {
    final updated = state.leaves.map((l) {
      if (l.id == leaveId) {
        return l.copyWith(
          status: status,
          reviewedBy: reviewedBy,
          reviewedAt: DateTime.now(),
          reviewComment: comment,
        );
      }
      return l;
    }).toList();
    state = state.copyWith(leaves: updated);
  }

  Future<void> cancelLeave(String leaveId) async {
    final updated = state.leaves.map((l) {
      if (l.id == leaveId) {
        return l.copyWith(status: LeaveStatus.cancelled);
      }
      return l;
    }).toList();
    state = state.copyWith(leaves: updated);
  }
}

final leaveProvider = StateNotifierProvider<LeaveNotifier, LeaveState>((ref) {
  return LeaveNotifier();
});

final myLeavesProvider = Provider<List<LeaveModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  final leaveState = ref.watch(leaveProvider);
  if (user == null) return [];
  return leaveState.getForEmployee(user.id);
});

final pendingLeavesProvider = Provider<List<LeaveModel>>((ref) {
  return ref.watch(leaveProvider).pendingLeaves;
});
