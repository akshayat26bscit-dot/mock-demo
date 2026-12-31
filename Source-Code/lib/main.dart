import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/community_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = CommunityController();
  await controller.initialize();
  runApp(ConnectaCommunityApp(controller: controller));
}
