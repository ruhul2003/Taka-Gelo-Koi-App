import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../data/local_storage_service.dart';

class AuthAccountInfo {
  const AuthAccountInfo({
    required this.uid,
    required this.displayName,
    required this.email,
    this.isAnonymous = false,
  });

  final String uid;
  final String displayName;
  final String email;
  final bool isAnonymous;
}

class AuthFailure implements Exception {
  const AuthFailure({
    required this.code,
    required this.message,
  });

  final String code;
  final String message;

  @override
  String toString() => message;
}

abstract class AuthService {
  AuthAccountInfo? currentUser();

  Future<AuthAccountInfo> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  });

  Future<AuthAccountInfo> signInWithEmail({
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset(String email);

  Future<AuthAccountInfo> signInWithGoogle();

  Future<AuthAccountInfo> signInAsGuest();

  Future<void> signOut();

  Future<void> deleteAccount();

  bool get hasPasswordAccount;

  Future<void> verifyCurrentPassword(String password);
}

/// Real Firebase Authentication + Google Sign-In implementation with local
/// offline fallback when the device cannot reach Firebase servers.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth, LocalStorageService? storage})
      : _auth = auth,
        _storage = storage;

  /// Web OAuth 2.0 client ID from `android/app/google-services.json` (`client_type: 3`).
  static const String _webClientId =
      '559515387615-4pvumkrh46r8418k386jctabu71i5vd1.apps.googleusercontent.com';

  final FirebaseAuth? _auth;
  final LocalStorageService? _storage;
  Future<void>? _googleInitFuture;
  AuthAccountInfo? _offlineUser;

  FirebaseAuth get _firebaseAuth => _auth ?? FirebaseAuth.instance;

  Future<void> _ensureGoogleInitialized() {
    return _googleInitFuture ??= GoogleSignIn.instance.initialize(
      serverClientId: _webClientId,
    );
  }

  AuthAccountInfo _fromFirebaseUser(User user, {String? fallbackName}) {
    final rawName = user.displayName?.trim() ?? '';
    final email = user.email?.trim() ?? '';
    final resolvedName = rawName.isNotEmpty
        ? rawName
        : (fallbackName != null && fallbackName.trim().isNotEmpty)
            ? fallbackName.trim()
            : (user.isAnonymous
                ? 'Guest User'
                : (email.contains('@') ? email.split('@').first : 'User'));
    return AuthAccountInfo(
      uid: user.uid,
      displayName: resolvedName,
      email: email,
      isAnonymous: user.isAnonymous,
    );
  }

  String _hashPassword(String email, String password) {
    final bytes = utf8.encode('${email.trim().toLowerCase()}::$password::tgk');
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    for (final b in bytes) {
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0xFFFFFFFF;
      h2 = ((h2 << 5) + h2 + b) & 0xFFFFFFFF;
    }
    return '${h1.toRadixString(16)}_${h2.toRadixString(16)}';
  }

  Future<void> _cacheLocalAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    final storage = _storage;
    if (storage == null) return;
    final key = email.trim().toLowerCase();
    final accounts = storage.loadOfflineAuthAccounts();
    accounts[key] = {
      'name': name.trim().isEmpty ? 'User' : name.trim(),
      'email': email.trim(),
      'hash': _hashPassword(key, password),
    };
    await storage.saveOfflineAuthAccounts(accounts);
  }

  Future<void> _setActiveOfflineSession(AuthAccountInfo info) async {
    _offlineUser = info;
    await _storage?.saveOfflineActiveSession({
      'uid': info.uid,
      'displayName': info.displayName,
      'email': info.email,
      'isAnonymous': info.isAnonymous,
    });
  }

  @override
  AuthAccountInfo? currentUser() {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) return _fromFirebaseUser(user);
    } catch (_) {}
    if (_offlineUser != null) return _offlineUser;
    final saved = _storage?.loadOfflineActiveSession();
    if (saved == null) return null;
    final info = AuthAccountInfo(
      uid: saved['uid'] as String? ?? 'local_user',
      displayName: saved['displayName'] as String? ?? 'User',
      email: saved['email'] as String? ?? '',
      isAnonymous: saved['isAnonymous'] as bool? ?? false,
    );
    _offlineUser = info;
    return info;
  }

  @override
  Future<AuthAccountInfo> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    final trimmedName = name.trim();
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure(
          code: 'no-user',
          message: 'Account could not be created. Please try again.',
        );
      }
      if (trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
        await user.reload();
      }
      await _cacheLocalAccount(
        name: trimmedName,
        email: trimmedEmail,
        password: password,
      );
      await _storage?.clearOfflineActiveSession();
      _offlineUser = null;
      return _fromFirebaseUser(
        _firebaseAuth.currentUser ?? user,
        fallbackName: trimmedName,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed' ||
          e.code == 'operation-not-allowed') {
        final storage = _storage;
        final key = trimmedEmail.toLowerCase();
        if (storage != null) {
          final accounts = storage.loadOfflineAuthAccounts();
          if (accounts.containsKey(key)) {
            throw const AuthFailure(
              code: 'email-already-in-use',
              message: 'An account already exists with this email.',
            );
          }
          await _cacheLocalAccount(
            name: trimmedName,
            email: trimmedEmail,
            password: password,
          );
        }
        final offline = AuthAccountInfo(
          uid: 'local_$key',
          displayName: trimmedName.isEmpty
              ? (trimmedEmail.contains('@')
                  ? trimmedEmail.split('@').first
                  : 'User')
              : trimmedName,
          email: trimmedEmail,
        );
        await _setActiveOfflineSession(offline);
        return offline;
      }
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<AuthAccountInfo> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure(
          code: 'no-user',
          message: 'Sign in failed. Please try again.',
        );
      }
      final info = _fromFirebaseUser(user);
      await _cacheLocalAccount(
        name: info.displayName,
        email: trimmedEmail,
        password: password,
      );
      await _storage?.clearOfflineActiveSession();
      _offlineUser = null;
      return info;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed') {
        final storage = _storage;
        if (storage != null) {
          final key = trimmedEmail.toLowerCase();
          final accounts = storage.loadOfflineAuthAccounts();
          final record = accounts[key];
          if (record != null) {
            if (record['hash'] == _hashPassword(key, password)) {
              final offline = AuthAccountInfo(
                uid: 'local_$key',
                displayName: record['name'] as String? ?? 'User',
                email: record['email'] as String? ?? trimmedEmail,
              );
              await _setActiveOfflineSession(offline);
              return offline;
            }
            throw const AuthFailure(
              code: 'wrong-password',
              message: 'Incorrect email or password.',
            );
          }
        }
      }
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<AuthAccountInfo> signInWithGoogle() async {
    try {
      await _ensureGoogleInitialized();
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        throw const AuthFailure(
          code: 'unsupported',
          message: 'Google Sign-In is not supported on this device.',
        );
      }
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      String? accessToken;
      try {
        final authorization = await account.authorizationClient
            .authorizationForScopes(const ['email', 'profile']);
        accessToken = authorization?.accessToken;
      } catch (_) {
        // idToken alone is sufficient for Firebase GoogleAuthProvider.credential.
      }

      if (idToken == null && accessToken == null) {
        throw const AuthFailure(
          code: 'missing-token',
          message: 'Google did not return an authentication token.',
        );
      }

      final oauthCredential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: accessToken,
      );
      final userCredential =
          await _firebaseAuth.signInWithCredential(oauthCredential);
      final user = userCredential.user;
      if (user == null) {
        throw const AuthFailure(
          code: 'no-user',
          message: 'Google sign in failed. Please try again.',
        );
      }
      return _fromFirebaseUser(
        user,
        fallbackName: account.displayName ?? account.email,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthFailure(
          code: 'canceled',
          message: 'Google sign in was canceled.',
        );
      }
      throw AuthFailure(
        code: e.code.name,
        message: e.description ?? 'Google sign in failed (${e.code.name}).',
      );
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<AuthAccountInfo> signInAsGuest() async {
    try {
      final credential = await _firebaseAuth.signInAnonymously();
      final user = credential.user;
      if (user == null) {
        return const AuthAccountInfo(
          uid: 'local_guest',
          displayName: 'Guest User',
          email: '',
          isAnonymous: true,
        );
      }
      return _fromFirebaseUser(user, fallbackName: 'Guest User');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'operation-not-allowed' ||
          e.code == 'network-request-failed' ||
          e.code == 'admin-restricted-operation') {
        const guest = AuthAccountInfo(
          uid: 'local_guest',
          displayName: 'Guest User',
          email: '',
          isAnonymous: true,
        );
        await _setActiveOfflineSession(guest);
        return guest;
      }
      throw _mapFirebaseError(e);
    } catch (_) {
      const guest = AuthAccountInfo(
        uid: 'local_guest',
        displayName: 'Guest User',
        email: '',
        isAnonymous: true,
      );
      await _setActiveOfflineSession(guest);
      return guest;
    }
  }

  @override
  Future<void> signOut() async {
    _offlineUser = null;
    await _storage?.clearOfflineActiveSession();
    try {
      await _firebaseAuth.signOut();
    } catch (_) {}
    try {
      await _ensureGoogleInitialized();
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }

  @override
  Future<void> deleteAccount() async {
    final activeOffline = _offlineUser;
    _offlineUser = null;
    await _storage?.clearOfflineActiveSession();
    if (activeOffline != null && activeOffline.email.isNotEmpty) {
      final storage = _storage;
      if (storage != null) {
        final accounts = storage.loadOfflineAuthAccounts();
        accounts.remove(activeOffline.email.trim().toLowerCase());
        await storage.saveOfflineAuthAccounts(accounts);
      }
    }
    final user = _firebaseAuth.currentUser;
    if (user == null) return;
    try {
      await user.delete();
      await signOut();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        throw const AuthFailure(
          code: 'requires-recent-login',
          message:
              'For security, please sign out and sign back in right before deleting your account.',
        );
      }
      throw _mapFirebaseError(e);
    }
  }

  @override
  bool get hasPasswordAccount {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null &&
          user.providerData.any((p) => p.providerId == 'password')) {
        return true;
      }
    } catch (_) {}
    final email = _offlineUser?.email.trim().toLowerCase() ?? '';
    if (email.isEmpty) return false;
    final accounts = _storage?.loadOfflineAuthAccounts() ?? const {};
    return accounts.containsKey(email);
  }

  @override
  Future<void> verifyCurrentPassword(String password) async {
    if (password.isEmpty) {
      throw const AuthFailure(
        code: 'empty-password',
        message: 'Please enter your password.',
      );
    }
    User? firebaseUser;
    try {
      firebaseUser = _firebaseAuth.currentUser;
    } catch (_) {}

    final email = (firebaseUser?.email ?? _offlineUser?.email ?? '').trim();
    if (email.isEmpty) {
      throw const AuthFailure(
        code: 'no-password',
        message: 'No password set on this account. Please verify with OTP.',
      );
    }

    if (firebaseUser != null &&
        firebaseUser.providerData.any((p) => p.providerId == 'password')) {
      try {
        final cred = EmailAuthProvider.credential(
          email: email,
          password: password,
        );
        await firebaseUser.reauthenticateWithCredential(cred);
        await _cacheLocalAccount(
          name: firebaseUser.displayName ?? 'User',
          email: email,
          password: password,
        );
        return;
      } on FirebaseAuthException catch (e) {
        if (e.code != 'network-request-failed') {
          if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
            throw const AuthFailure(
              code: 'wrong-password',
              message: 'Incorrect password.',
            );
          }
          throw _mapFirebaseError(e);
        }
      }
    }

    final key = email.toLowerCase();
    final accounts = _storage?.loadOfflineAuthAccounts() ?? const {};
    final record = accounts[key];
    if (record == null) {
      throw const AuthFailure(
        code: 'no-password',
        message: 'Password verification unavailable. Please use OTP.',
      );
    }
    if (record['hash'] != _hashPassword(key, password)) {
      throw const AuthFailure(
        code: 'wrong-password',
        message: 'Incorrect password.',
      );
    }
  }

  AuthFailure _mapFirebaseError(FirebaseAuthException e) {
    final msg = switch (e.code) {
      'email-already-in-use' => 'An account already exists with this email.',
      'invalid-email' => 'Please enter a valid email address.',
      'weak-password' => 'Password is too weak (use at least 6 characters).',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' =>
        'Incorrect email or password.',
      'user-disabled' => 'This account has been disabled.',
      'too-many-requests' => 'Too many attempts. Please try again in a moment.',
      'network-request-failed' =>
        'No internet connection. Check your network and try again.',
      'operation-not-allowed' =>
        'This sign-in method is not enabled in Firebase Console.',
      _ => e.message ?? 'Authentication failed (${e.code}).',
    };
    return AuthFailure(code: e.code, message: msg);
  }
}

/// Offline auth fallback used in automated widget/unit tests.
class LocalAuthService implements AuthService {
  AuthAccountInfo? _user;
  String? _password;

  @override
  AuthAccountInfo? currentUser() => _user;

  @override
  Future<AuthAccountInfo> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    _password = password;
    _user = AuthAccountInfo(
      uid: 'local_${email.trim()}',
      displayName: name.trim().isEmpty ? 'User' : name.trim(),
      email: email.trim(),
    );
    return _user!;
  }

  @override
  Future<AuthAccountInfo> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _password = password;
    final trimmed = email.trim();
    _user = AuthAccountInfo(
      uid: 'local_$trimmed',
      displayName: trimmed.contains('@') ? trimmed.split('@').first : trimmed,
      email: trimmed,
    );
    return _user!;
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<AuthAccountInfo> signInWithGoogle() async {
    _user = const AuthAccountInfo(
      uid: 'local_google',
      displayName: 'Google User',
      email: 'google@example.com',
    );
    return _user!;
  }

  @override
  Future<AuthAccountInfo> signInAsGuest() async {
    _user = const AuthAccountInfo(
      uid: 'local_guest',
      displayName: 'Guest User',
      email: '',
      isAnonymous: true,
    );
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _password = null;
  }

  @override
  Future<void> deleteAccount() async {
    _user = null;
    _password = null;
  }

  @override
  bool get hasPasswordAccount =>
      _user != null && !_user!.isAnonymous && _password != null;

  @override
  Future<void> verifyCurrentPassword(String password) async {
    if (!hasPasswordAccount) {
      throw const AuthFailure(
        code: 'no-password',
        message: 'No password set. Please verify with OTP.',
      );
    }
    if (password != _password) {
      throw const AuthFailure(
        code: 'wrong-password',
        message: 'Incorrect password.',
      );
    }
  }
}
