import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_book_shelf_app/controller/auth_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('creates an account and signs out through Firebase Auth', () async {
    final auth = MockFirebaseAuth();
    final controller = AuthController(auth: auth);
    await controller.signUp('reader@example.com', 'password123');

    expect(controller.currentEmail.value, 'reader@example.com');

    await controller.signOut();
    expect(controller.currentEmail.value, isNull);

    await controller.signIn('reader@example.com', 'password123');
    expect(controller.currentEmail.value, 'reader@example.com');
  });

  test('restores the current Firebase user during initialization', () async {
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(email: 'reader@example.com'),
    );
    final controller = AuthController(auth: auth);

    await controller.initialize();

    expect(controller.currentEmail.value, 'reader@example.com');
    expect(controller.isInitializing.value, isFalse);
  });

  test('rejects invalid credentials before calling Firebase Auth', () async {
    final controller = AuthController(auth: MockFirebaseAuth());
    await expectLater(
      controller.signUp('not-an-email', 'password123'),
      throwsA(isA<AuthFailure>()),
    );
    await expectLater(
      controller.signUp('reader@example.com', 'short'),
      throwsA(isA<AuthFailure>()),
    );
    await expectLater(
      controller.signIn('reader@example.com', ''),
      throwsA(isA<AuthFailure>()),
    );
  });
}
