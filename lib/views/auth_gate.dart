import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/auth_controller.dart';
import 'auth_screen.dart';
import 'book_view.dart';

class AuthGate extends StatelessWidget {
  AuthGate({super.key});

  final AuthController controller = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isInitializing.value) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }

      final error = controller.initializationError.value;
      if (error != null) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: controller.initialize,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      return controller.currentEmail.value == null
          ? AuthScreen(controller: controller)
          : BookView();
    });
  }
}
