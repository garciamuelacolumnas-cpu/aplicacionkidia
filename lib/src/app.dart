import 'package:flutter/material.dart';
import 'package:kidia/src/core/themes/app_theme.dart';
import 'package:kidia/src/features/auth/presentation/providers/auth_provider.dart';
import '../injection_container.dart' as di;
import 'package:kidia/src/splash_screen.dart';
import 'package:provider/provider.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuthProvider>(
      create: (_) => di.sl<AuthProvider>(),
      child: MaterialApp(
          title: 'KID-IA APP',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const SplashScreen()),
    );
  }
}
