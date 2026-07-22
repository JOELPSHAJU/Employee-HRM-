import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/employee_model.dart';

class EmployeeState {
  final List<EmployeeModel> employees;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final String? selectedDepartment;

  const EmployeeState({
    this.employees = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
    this.selectedDepartment,
  });

  List<EmployeeModel> get filteredEmployees {
    var result = employees;
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      result = result
          .where((e) =>
              e.name.toLowerCase().contains(q) ||
              e.email.toLowerCase().contains(q) ||
              e.designation.toLowerCase().contains(q) ||
              e.department.toLowerCase().contains(q) ||
              e.employeeId.toLowerCase().contains(q))
          .toList();
    }
    if (selectedDepartment != null && selectedDepartment!.isNotEmpty) {
      result = result
          .where((e) =>
              e.department.toLowerCase() == selectedDepartment!.toLowerCase())
          .toList();
    }
    return result;
  }

  EmployeeState copyWith({
    List<EmployeeModel>? employees,
    bool? isLoading,
    String? error,
    String? searchQuery,
    String? selectedDepartment,
  }) {
    return EmployeeState(
      employees: employees ?? this.employees,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedDepartment: selectedDepartment ?? this.selectedDepartment,
    );
  }
}

class EmployeeNotifier extends StateNotifier<EmployeeState> {
  EmployeeNotifier() : super(const EmployeeState()) {
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 800)); // Simulate fetch
    state = state.copyWith(employees: mockEmployees, isLoading: false);
  }

  void search(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void filterByDepartment(String? department) {
    state = state.copyWith(selectedDepartment: department);
  }

  void updateEmployee(EmployeeModel updated) {
    final employees = state.employees.map((e) {
      return e.id == updated.id ? updated : e;
    }).toList();
    state = state.copyWith(employees: employees);
  }

  Future<void> refresh() => _loadEmployees();
}

final employeeProvider =
    StateNotifierProvider<EmployeeNotifier, EmployeeState>((ref) {
  return EmployeeNotifier();
});

final employeeByIdProvider =
    Provider.family<EmployeeModel?, String>((ref, id) {
  final employees = ref.watch(employeeProvider).employees;
  try {
    return employees.firstWhere((e) => e.id == id);
  } catch (_) {
    return null;
  }
});
