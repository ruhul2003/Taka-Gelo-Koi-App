import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'data/local_storage_service.dart';
import 'screens/app_shell.dart';
import 'state/finance_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorageService.create();
  final controller = FinanceController(storage);
  await controller.init();

  runApp(TakaGeloKoiApp(controller: controller));
}

class TakaGeloKoiApp extends StatelessWidget {
  const TakaGeloKoiApp({
    super.key,
    required this.controller,
  });

  final FinanceController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Taka Gelo Koi',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: controller.themeMode,
          home: AppShell(controller: controller),
        );
      },
    );
  }
}
