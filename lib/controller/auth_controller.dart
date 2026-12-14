import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  AuthController({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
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
      final user = await _auth.authStateChanges().first;
      currentEmail.value = user?.email;
    } on FirebaseAuthException catch (error) {
      initializationError.value = _messageFor(error);
    } on Exception catch (error) {
      initializationError.value =
          'Impossible de charger la session Firebase : $error';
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

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      currentEmail.value = credential.user?.email ?? normalizedEmail;
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageFor(error));
    }
  }

  Future<void> signIn(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!_isValidEmail(normalizedEmail) || password.isEmpty) {
      throw const AuthFailure('Adresse e-mail ou mot de passe incorrect.');
    }

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      currentEmail.value = credential.user?.email ?? normalizedEmail;
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageFor(error));
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      currentEmail.value = null;
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageFor(error));
    }
  }

  String _messageFor(FirebaseAuthException error) {
    return switch (error.code) {
      'email-already-in-use' => 'Un compte existe déjà pour cette adresse.',
      'invalid-email' => 'Veuillez saisir une adresse e-mail valide.',
      'weak-password' => 'Le mot de passe doit contenir au moins 8 caractères.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'Adresse e-mail ou mot de passe incorrect.',
      'too-many-requests' =>
        'Trop de tentatives. Veuillez réessayer plus tard.',
      'network-request-failed' =>
        'Connexion impossible. Vérifiez votre accès à Internet.',
      'operation-not-allowed' =>
        'La connexion par e-mail et mot de passe n’est pas activée.',
      _ => error.message ?? 'Une erreur Firebase Auth est survenue.',
    };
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
