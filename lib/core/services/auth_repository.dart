import 'package:firebase_auth/firebase_auth.dart';

/// Уся взаємодія з Firebase Authentication ізольована від віджетів.
class AuthRepository {
  AuthRepository._();
  static final AuthRepository instance = AuthRepository._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> authStateChanges() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await credential.user?.updateDisplayName(name.trim());
    await credential.user?.reload();
  }

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> resetPassword({required String email}) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  /// Повертає true, якщо на новий email надіслано підтвердження.
  /// Firebase змінить email лише після переходу за посиланням у листі.
  Future<bool> updateProfile({
    required String name,
    required String email,
    String? photoUrl,
  }) async {
    final user = _requireUser();
    if (user.displayName != name.trim()) {
      await user.updateDisplayName(name.trim());
    }
    if (user.photoURL != photoUrl) {
      await user.updatePhotoURL(photoUrl);
    }
    final emailChanged = user.email != email.trim();
    if (emailChanged) {
      await user.verifyBeforeUpdateEmail(email.trim());
    }
    await user.reload();
    return emailChanged;
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _requireUser();
    final email = user.email;
    if (email == null) {
      throw StateError('Зміна пароля доступна лише для входу через email.');
    }
    // Повторна автентифікація забезпечує виконання вимоги recent-login.
    final credential = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  Future<void> signOut() => _auth.signOut();

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Спочатку увійдіть в акаунт.');
    return user;
  }
}

String readableAuthError(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
        return 'Некоректна адреса електронної пошти.';
      case 'email-already-in-use':
        return 'Ця адреса вже використовується.';
      case 'weak-password':
        return 'Пароль надто слабкий. Виберіть складніший.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Не вдалося увійти. Перевірте email і пароль.';
      case 'too-many-requests':
        return 'Забагато спроб. Спробуйте пізніше.';
      case 'network-request-failed':
        return 'Немає з’єднання з інтернетом. Перевірте мережу.';
      case 'requires-recent-login':
        return 'Для цієї дії необхідно повторно увійти в акаунт.';
      case 'invalid-verification-code':
      case 'expired-action-code':
        return 'Код підтвердження недійсний або термін дії минув.';
      case 'operation-not-allowed':
        return 'Цей спосіб входу не увімкнений у Firebase Console.';
      default:
        return 'Помилка авторизації (${error.code}). Спробуйте ще раз.';
    }
  }
  if (error is StateError) return error.message.toString();
  return 'Не вдалося виконати дію. Перевірте з’єднання та спробуйте ще раз.';
}
