import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/auth_controller.dart';
import 'providers/community_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = CommunityController();
  final authController = AuthController();
  await Future.wait<void>([
    controller.initialize(),
    authController.initialize(),
  ]);
  runApp(
    ConnectaCommunityApp(
      controller: controller,
      authController: authController,
    ),
  );
}
