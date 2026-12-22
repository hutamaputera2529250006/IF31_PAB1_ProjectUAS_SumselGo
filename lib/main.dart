import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:if31_pab1_projectuas_sumselgo/screens/edit_profile_screen.dart';
import 'package:if31_pab1_projectuas_sumselgo/screens/main_screen.dart';
import 'package:if31_pab1_projectuas_sumselgo/screens/sign_in_screen.dart';
import 'package:if31_pab1_projectuas_sumselgo/screens/sign_up_screen.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_colors.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AkunService.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SumselGo',
      theme: AppTheme.light,
      builder: (BuildContext context, Widget? child) {
        if (!kIsWeb) return child!;
        return ColoredBox(
          color: AppColors.divider,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: child,
            ),
          ),
        );
      },
      // TODO: 1. Rute dasar '/' membuka MainScreen, tab awal bisa dikirim lewat
      // argumen rute.
      // TODO: 2. Rute '/signin' dan '/signup' membuka layar Masuk dan Daftar.
      // TODO: 3. Rute '/editprofile' membuka layar Edit Profil.
      initialRoute: '/',
      routes: <String, WidgetBuilder>{
        '/': (BuildContext context) {
          final Object? arguments = ModalRoute.of(context)?.settings.arguments;
          return MainScreen(initialIndex: arguments is int ? arguments : 0);
        },
        '/signin': (BuildContext context) => const SignInScreen(),
        '/signup': (BuildContext context) => const SignUpScreen(),
        '/editprofile': (BuildContext context) => const EditProfileScreen(),
      },
    );
  }
}