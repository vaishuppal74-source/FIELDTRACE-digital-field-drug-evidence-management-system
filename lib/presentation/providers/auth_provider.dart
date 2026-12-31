
import 'package:material_ui/material_ui.dart';

import '../../data/services/auth_service.dart';
import '../../domain/entities/officer.dart';

enum AuthStatus {
  idle,
  loading,
  authenticated,
  error,
}

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService();

  AuthStatus status = AuthStatus.loading;
  Officer? officer;
  String? errorMessage;

  bool get isAuthenticated => officer != null;

  /// Restore an existing Supabase session when the app starts.
  Future<void> restoreSession() async {
    status = AuthStatus.loading;
    notifyListeners();

    try {
      officer = await _authService.getCurrentOfficer();
      status = officer != null
          ? AuthStatus.authenticated
          : AuthStatus.idle;
    } catch (_) {
      officer = null;
      status = AuthStatus.idle;
    }

    notifyListeners();
  }

  void registerOfficer(Officer registeredOfficer) {
    officer = registeredOfficer;
    status = AuthStatus.authenticated;
    errorMessage = null;
    notifyListeners();
  }

  Future<bool> login({
    required String badgeNumber,
    required String password,
  }) async {
    status = AuthStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      officer = await _authService.login(
        badgeNumber: badgeNumber,
        password: password,
      );

      status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      officer = null;
      status = AuthStatus.error;
      errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      officer = null;
      status = AuthStatus.error;
      errorMessage = 'Something went wrong. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
    } finally {
      officer = null;
      status = AuthStatus.idle;
      errorMessage = null;
      notifyListeners();
    }
  }

  void clearError() {
    errorMessage = null;
    notifyListeners();
  }
}
