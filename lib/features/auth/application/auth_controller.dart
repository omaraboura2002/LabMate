import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_auth_repository.dart';
import '../domain/entities/app_user.dart';
import '../domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return MockAuthRepository();
});

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthController(repository);
});

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository)
      : super(AuthState(user: _repository.currentUser, isLoading: false)) {
    _subscription = _repository.authStateChanges().listen((user) {
      state = state.copyWith(
        user: user,
        isLoading: false,
        clearError: true,
        clearUser: user == null,
      );
    });
  }

  final AuthRepository _repository;
  StreamSubscription<AppUser?>? _subscription;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<bool> signIn({
    required String identifier,
    required String password,
  }) {
    return _runGuarded(() async {
      await _repository.signIn(identifier: identifier, password: password);
    });
  }

  Future<bool> register({
    required String fullName,
    required String identifier,
    required String password,
    required int age,
    required ProfileGender gender,
    required AuthMethod authMethod,
  }) {
    return _runGuarded(() async {
      await _repository.register(
        fullName: fullName,
        identifier: identifier,
        password: password,
        age: age,
        gender: gender,
        authMethod: authMethod,
      );
    });
  }

  Future<bool> continueAsGuest() {
    return _runGuarded(() async {
      await _repository.continueAsGuest();
    });
  }

  Future<bool> updateProfile({
    required int age,
    required ProfileGender gender,
  }) {
    return _runGuarded(() async {
      await _repository.updateProfile(age: age, gender: gender);
    });
  }

  Future<bool> sendPasswordResetEmail({
    required String email,
  }) async {
    state = state.copyWith(clearError: true);
    try {
      await _repository.sendPasswordResetEmail(email: email);
      state = state.copyWith(clearError: true);
      return true;
    } on AuthFailure catch (error) {
      state = state.copyWith(errorMessage: error.message);
      return false;
    } catch (_) {
      state = state.copyWith(errorMessage: 'Unexpected error');
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _runGuarded(() async {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    });
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await _repository.signOut();
    state = state.copyWith(
      isLoading: false,
      clearError: true,
      clearUser: true,
    );
  }

  Future<bool> _runGuarded(Future<void> Function() action) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await action();
      state = state.copyWith(isLoading: false, clearError: true);
      return true;
    } on AuthFailure catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unexpected error',
      );
      return false;
    }
  }
}

class AuthState {
  const AuthState({
    required this.user,
    required this.isLoading,
    this.errorMessage,
  });

  final AppUser? user;
  final bool isLoading;
  final String? errorMessage;

  AuthState copyWith({
    AppUser? user,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return AuthState(
      user: clearUser ? null : user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
