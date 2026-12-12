import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';
import '../model/user_model.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  bool _resetLoading = false;
  String? _resetMessage;
  String? _resetError;
  bool _otpVerified = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _user?.role == 'ADMIN';

  bool get resetLoading => _resetLoading;
  String? get resetMessage => _resetMessage;
  String? get resetError => _resetError;
  bool get otpVerified => _otpVerified;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _authService.signInWithEmailAndPassword(email, password);
      notifyListeners();
      return _user != null;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserModel?> createUser({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final created = await _authService.createUserWithEmailAndPassword(
        email: email,
        password: password,
        name: name,
        role: role,
      );
      notifyListeners();
      return created;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<List<UserModel>> get usersStream => _authService.getUsers();

  Future<void> logout() async {
    await _authService.signOut();
    _user = null;
    notifyListeners();
  }

  Future<bool> updateUser(UserModel user) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.updateUser(user);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteUser(String uid) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.deleteUser(uid);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> changePassword(
      String currentPassword, String newPassword) async {
    if (_user == null) return false;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _authService.changePassword(
        _user!.uid,
        currentPassword,
        newPassword,
      );
      notifyListeners();
      return success;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> requestPasswordReset(String email) async {
    _resetLoading = true;
    _resetError = null;
    _resetMessage = null;
    notifyListeners();

    try {
      await _authService.requestPasswordReset(email);
      _resetMessage =
          'If an account exists for this email, an OTP has been sent to it.';
      notifyListeners();
      return true;
    } catch (e) {
      _resetError = e.toString();
      notifyListeners();
      return false;
    } finally {
      _resetLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyOTP(String email, String otp) async {
    _resetLoading = true;
    _resetError = null;
    notifyListeners();

    try {
      final success = await _authService.verifyOTP(email, otp);
      if (success) {
        _otpVerified = true;
        notifyListeners();
        return true;
      }
      _resetError = 'Invalid or expired OTP.';
      notifyListeners();
      return false;
    } catch (e) {
      _resetError = e.toString();
      notifyListeners();
      return false;
    } finally {
      _resetLoading = false;
      notifyListeners();
    }
  }

  Future<bool> resetPassword(String email, String newPassword) async {
    _resetLoading = true;
    _resetError = null;
    notifyListeners();

    try {
      final success = await _authService.resetPassword(
        email,
        newPassword,
      );
      if (success) {
        _resetMessage = 'Password reset successful.';
        _otpVerified = false;
        notifyListeners();
        return true;
      }
      _resetError = 'Password reset failed.';
      notifyListeners();
      return false;
    } catch (e) {
      _resetError = e.toString();
      notifyListeners();
      return false;
    } finally {
      _resetLoading = false;
      notifyListeners();
    }
  }

  void clearResetState() {
    _resetMessage = null;
    _resetError = null;
    _otpVerified = false;
    notifyListeners();
  }
}
