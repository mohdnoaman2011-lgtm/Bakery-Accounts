import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'screens/splash_screen.dart';
import 'state/app_controller.dart';
import 'state/app_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(BakeryApp(controller: await AppController.load()));
}

class BakeryApp extends StatelessWidget {
  const BakeryApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: MaterialApp(
        title: defaultAppName,
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const SplashScreen(),
      ),
    );
  }
}
