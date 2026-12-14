import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'data/local_storage_service.dart';
import 'screens/app_shell.dart';
import 'screens/auth_screen.dart';
import 'services/auth_service.dart';
import 'state/finance_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  try {
    await Firebase.initializeApp();
    firebaseReady = Firebase.apps.isNotEmpty;
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }
  final storage = await LocalStorageService.create();
  final controller = FinanceController(
    storage,
    authService: firebaseReady
        ? FirebaseAuthService(storage: storage)
        : LocalAuthService(),
  );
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
          themeAnimationDuration: const Duration(milliseconds: 320),
          themeAnimationCurve: Curves.easeInOutCubic,
          scrollBehavior: const _SmoothScrollBehavior(),
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 340),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: controller.settings.isSignedIn
                ? AppShell(
                    key: const ValueKey('app_shell'),
                    controller: controller,
                  )
                : AuthScreen(
                    key: const ValueKey('auth_screen'),
                    controller: controller,
                  ),
          ),
        );
      },
    );
  }
}

class _SmoothScrollBehavior extends MaterialScrollBehavior {
  const _SmoothScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }
}
