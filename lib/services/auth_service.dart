import 'package:flutter/foundation.dart';
import 'package:product_management_application/controllers/auth_controller.dart';
import 'package:product_management_application/models/user_model.dart';

/// A lightweight singleton service that holds current user state and initialization
/// status. It mirrors the React `authContext` pattern using ValueNotifiers so
/// widgets can listen to changes without adding external dependencies.
class AuthService {
  AuthService._private();
  static final AuthService _instance = AuthService._private();
  factory AuthService() => _instance;

  /// Prefer `AuthService.instance` to avoid accidental constructor ambiguities
  /// and make usage explicit across the codebase.
  static AuthService get instance => _instance;

  final AuthController _auth = AuthController();

  /// Current user; widgets can listen to this ValueNotifier to react to user changes.
  final ValueNotifier<UserModel?> currentUser = ValueNotifier<UserModel?>(null);

  /// Initialization flag. True while the service checks token and attempts to fetch user.
  final ValueNotifier<bool> initializing = ValueNotifier<bool>(true);

  /// Initialize by checking stored token and fetching `/me` if token exists.
  Future<void> init() async {
    try {
      final hasToken = await _auth.initTokenFromStorage();
      if (hasToken) {
        try {
          final meJson = await _auth.getMe();
          currentUser.value = UserModel.fromJson(meJson);
        } catch (_) {
          currentUser.value = null;
        }
      } else {
        currentUser.value = null;
      }
    } catch (_) {
      currentUser.value = null;
    } finally {
      initializing.value = false;
    }
  }

  /// Login, then refresh current user from the backend and notify listeners.
  Future<UserModel?> login(String email, String password) async {
    final ok = await _auth.login(email, password);
    if (ok) {
      final meJson = await _auth.getMe();
      final u = UserModel.fromJson(meJson);
      currentUser.value = u;
      return u;
    }
    return null;
  }

  Future<void> logout() async {
    await _auth.logout();
    currentUser.value = null;
  }
}
