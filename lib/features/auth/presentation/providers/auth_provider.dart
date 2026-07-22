import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/models/user_model.dart';

// Auth state
class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  Future<bool> login(String email, String password, UserRole role) async {
    state = state.copyWith(isLoading: true, error: null);
    await Future.delayed(const Duration(milliseconds: 1200)); // Simulate network

    UserModel user;
    switch (role) {
      case UserRole.admin:
        user = MockUsers.admin;
        break;
      case UserRole.hrManager:
        user = MockUsers.hrManager;
        break;
      case UserRole.employee:
        user = MockUsers.employee;
        break;
    }

    state = state.copyWith(
      isLoading: false,
      user: user,
      isAuthenticated: true,
    );
    return true;
  }

  void logout() {
    state = const AuthState();
  }

  void updateUser(UserModel updatedUser) {
    state = state.copyWith(user: updatedUser);
  }
}

// Providers
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authProvider).user;
});

final userRoleProvider = Provider<UserRole>((ref) {
  return ref.watch(currentUserProvider)?.userRole ?? UserRole.employee;
});
