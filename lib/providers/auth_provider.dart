import '../repositories/profile_repository.dart';

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/services/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository.instance;

  late final StreamSubscription<User?> _subscription;

  User? _user;
  bool _isLoading = false;
  bool _isInitializing = true;
  bool _disposed = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  bool get isAuthenticated => _user != null;
  String? get error => _error;

  AuthProvider() {
    _subscription = FirebaseAuth.instance.userChanges().listen(
      (user) {
        _user = user;
        if (user != null) {
          unawaited(_syncProfile(user));
        }
        _isInitializing = false;
        _notify();
      },
      onError: (Object error) {
        _error = readableAuthError(error);
        _isInitializing = false;
        _notify();
      },
    );
  }

  Future<void> _syncProfile(User user) async {
    try {
      await ProfileRepository().saveProfile(user);
    } catch (error) {
      debugPrint('Profile synchronization failed: $error');
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<T> _execute<T>(Future<T> Function() action) async {
    _isLoading = true;
    _error = null;
    _notify();

    try {
      final result = await action();
      _user = _repository.currentUser;
      if (_user != null) {
        unawaited(_syncProfile(_user!));
      }
      return result;
    } catch (error) {
      _error = readableAuthError(error);
      rethrow;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<void> signIn({required String email, required String password}) =>
      _execute(() => _repository.signIn(email: email, password: password));

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) => _execute(
    () => _repository.signUp(name: name, email: email, password: password),
  );

  Future<void> resetPassword({required String email}) =>
      _execute(() => _repository.resetPassword(email: email));

  Future<bool> updateProfile({
    required String name,
    required String email,
    String? photoUrl,
  }) => _execute(
    () =>
        _repository.updateProfile(name: name, email: email, photoUrl: photoUrl),
  );

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _execute(
    () => _repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    ),
  );

  Future<void> signOut() => _execute(() => _repository.signOut());

  @override
  void dispose() {
    _disposed = true;
    _subscription.cancel();
    super.dispose();
  }
}
