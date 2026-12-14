import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  static const _accountsKey = 'bookshelf_demo_accounts_v1';
  static const _activeEmailKey = 'bookshelf_demo_active_email';

  final isInitializing = true.obs;
  final currentEmail = RxnString();
  final initializationError = RxnString();

  @override
  void onInit() {
    super.onInit();
    initialize();
  }

  Future<void> initialize() async {
    isInitializing.value = true;
    initializationError.value = null;

    try {
      final prefs = await SharedPreferences.getInstance();
      final activeEmail = prefs.getString(_activeEmailKey);
      final accounts = _readAccounts(prefs.getString(_accountsKey));

      if (activeEmail != null && accounts.containsKey(activeEmail)) {
        currentEmail.value = activeEmail;
      } else {
        currentEmail.value = null;
        if (activeEmail != null) {
          await prefs.remove(_activeEmailKey);
        }
      }
    } on Exception catch (error) {
      initializationError.value =
          'Impossible de charger la session locale : $error';
    } finally {
      isInitializing.value = false;
    }
  }

  Future<void> signUp(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!_isValidEmail(normalizedEmail)) {
      throw const AuthFailure('Veuillez saisir une adresse e-mail valide.');
    }
    if (password.length < 8) {
      throw const AuthFailure(
        'Le mot de passe doit contenir au moins 8 caractères.',
      );
    }

    final prefs = await SharedPreferences.getInstance();
    final accounts = _readAccounts(prefs.getString(_accountsKey));
    if (accounts.containsKey(normalizedEmail)) {
      throw const AuthFailure('Un compte existe déjà pour cette adresse.');
    }

    final salt = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    final passwordHash = _hashPassword(password, salt);
    accounts[normalizedEmail] = {
      'salt': base64Encode(salt),
      'passwordHash': passwordHash,
    };

    if (!await prefs.setString(_accountsKey, jsonEncode(accounts))) {
      throw const AuthFailure('Le compte n’a pas pu être enregistré.');
    }
    if (!await prefs.setString(_activeEmailKey, normalizedEmail)) {
      throw const AuthFailure('La session n’a pas pu être enregistrée.');
    }

    currentEmail.value = normalizedEmail;
  }

  Future<void> signIn(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!_isValidEmail(normalizedEmail) || password.isEmpty) {
      throw const AuthFailure('Adresse e-mail ou mot de passe incorrect.');
    }

    final prefs = await SharedPreferences.getInstance();
    final accounts = _readAccounts(prefs.getString(_accountsKey));
    final account = accounts[normalizedEmail];
    if (account is! Map) {
      throw const AuthFailure('Adresse e-mail ou mot de passe incorrect.');
    }

    final storedSalt = account['salt'];
    final storedHash = account['passwordHash'];
    if (storedSalt is! String || storedHash is! String) {
      throw const AuthFailure('Les données du compte local sont invalides.');
    }

    final salt = base64Decode(storedSalt);
    if (_hashPassword(password, salt) != storedHash) {
      throw const AuthFailure('Adresse e-mail ou mot de passe incorrect.');
    }

    if (!await prefs.setString(_activeEmailKey, normalizedEmail)) {
      throw const AuthFailure('La session n’a pas pu être enregistrée.');
    }
    currentEmail.value = normalizedEmail;
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_activeEmailKey);
    currentEmail.value = null;
  }

  Map<String, dynamic> _readAccounts(String? encodedAccounts) {
    if (encodedAccounts == null || encodedAccounts.isEmpty) {
      return {};
    }

    final decoded = jsonDecode(encodedAccounts);
    if (decoded is! Map) {
      throw const AuthFailure('Les données des comptes locaux sont invalides.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  String _hashPassword(String password, List<int> salt) {
    return sha256.convert([...salt, ...utf8.encode(password)]).toString();
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }
}

class AuthFailure implements Exception {
  final String message;

  const AuthFailure(this.message);

  @override
  String toString() => message;
}
