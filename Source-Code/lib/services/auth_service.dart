import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../models/user_account.dart';
import 'storage_service.dart';

/// Result returned from authentication actions.
class AuthResult {
  const AuthResult._({required this.success, this.errorMessage});

  const AuthResult.ok() : this._(success: true);
  const AuthResult.failure(String message)
      : this._(success: false, errorMessage: message);

  final bool success;
  final String? errorMessage;
}

/// Offline-first local authentication and session controller.
///
/// NOTE: Intended for local prototyping and demo persistence. Swap this
/// service implementation with a backend provider (e.g., Firebase Auth)
/// for production deployments.
class AuthService extends ChangeNotifier {
  AuthService(this._storage);

  final StorageService _storage;

  final List<UserAccount> _accounts = [];
  UserAccount? _currentUser;

  UserAccount? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  /// Loads persisted local accounts and active session.
  Future<void> load() async {
    final rawUsers = _storage.getString(AppConstants.usersStorageKey);
    _accounts.clear();
    if (rawUsers != null && rawUsers.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawUsers) as List<dynamic>;
        for (final entry in decoded) {
          if (entry is Map<String, dynamic>) {
            _accounts.add(UserAccount.fromJson(entry));
          }
        }
      } catch (_) {
        // Ignore malformed local data and start cleanly.
      }
    }

    final activeEmail = _storage.getString(AppConstants.activeUserStorageKey);
    if (activeEmail != null && activeEmail.isNotEmpty) {
      _currentUser = _findByEmail(activeEmail);
    }
    notifyListeners();
  }

  /// Registers a new local user account and signs them in.
  Future<AuthResult> signUp({
    required String username,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedUsername = username.trim();

    if (_findByEmail(normalizedEmail) != null) {
      return const AuthResult.failure(
        'An account with this email already exists. Please log in.',
      );
    }

    final account = UserAccount(
      username: trimmedUsername,
      email: normalizedEmail,
      passwordDigest: _digestPassword(normalizedEmail, password),
      createdAt: DateTime.now(),
    );

    _accounts.add(account);
    _currentUser = account;
    await _persistAccounts();
    await _storage.setString(
      AppConstants.activeUserStorageKey,
      normalizedEmail,
    );
    notifyListeners();
    return const AuthResult.ok();
  }

  /// Signs in an existing local user with email and password.
  Future<AuthResult> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final account = _findByEmail(normalizedEmail);

    if (account == null) {
      return const AuthResult.failure(
        'No account found for this email. Try signing up first.',
      );
    }

    final expected = _digestPassword(normalizedEmail, password);
    if (account.passwordDigest != expected) {
      return const AuthResult.failure(
        'Incorrect password. Please try again.',
      );
    }

    _currentUser = account;
    if (rememberMe) {
      await _storage.setString(
        AppConstants.activeUserStorageKey,
        normalizedEmail,
      );
    } else {
      await _storage.remove(AppConstants.activeUserStorageKey);
    }
    notifyListeners();
    return const AuthResult.ok();
  }

  /// Clears the active user session.
  Future<void> signOut() async {
    _currentUser = null;
    await _storage.remove(AppConstants.activeUserStorageKey);
    notifyListeners();
  }

  UserAccount? _findByEmail(String normalizedEmail) {
    for (final account in _accounts) {
      if (account.email == normalizedEmail) return account;
    }
    return null;
  }

  Future<void> _persistAccounts() {
    final encoded = jsonEncode(_accounts.map((a) => a.toJson()).toList());
    return _storage.setString(AppConstants.usersStorageKey, encoded);
  }

  /// Deterministic FNV-1a digest for local demo verification only.
  static String _digestPassword(String salt, String password) {
    final input = utf8.encode('cleana:$salt:$password');
    var hash = 0x811c9dc5;
    for (final byte in input) {
      hash ^= byte;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
