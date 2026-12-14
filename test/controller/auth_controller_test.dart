import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_book_shelf_app/controller/auth_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('creates an account and restores its signed-in session', () async {
    final controller = AuthController();
    await controller.signUp('reader@example.com', 'password123');

    expect(controller.currentEmail.value, 'reader@example.com');

    final restoredController = AuthController();
    await restoredController.initialize();

    expect(restoredController.currentEmail.value, 'reader@example.com');
  });

  test('rejects duplicate accounts and invalid passwords', () async {
    final controller = AuthController();
    await controller.signUp('reader@example.com', 'password123');

    await expectLater(
      controller.signUp('reader@example.com', 'anotherpass'),
      throwsA(isA<AuthFailure>()),
    );
    await controller.signOut();
    await expectLater(
      controller.signIn('reader@example.com', 'wrongpass'),
      throwsA(isA<AuthFailure>()),
    );
    await controller.signIn('reader@example.com', 'password123');
    expect(controller.currentEmail.value, 'reader@example.com');
  });
}
