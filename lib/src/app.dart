import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:kidia/src/core/services/connectivity_service.dart';
import 'package:kidia/src/core/themes/app_theme.dart';
import 'package:kidia/src/evidence/evidence.dart';
import 'package:kidia/src/features/auth/presentation/pages/login_page.dart';
import 'package:kidia/src/features/auth/presentation/pages/register_page.dart';
import 'package:kidia/src/features/auth/presentation/providers/auth_provider.dart';
import 'package:kidia/src/features/educational/presentation/pages/educational_page.dart';
import 'package:kidia/src/features/home/presentation/pages/home_page.dart';
import 'package:kidia/src/features/home/presentation/pages/settings_page.dart';
import 'package:kidia/src/prizes.dart';
import '../injection_container.dart' as di;
import 'package:kidia/src/splash_screen.dart';
import 'package:provider/provider.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => di.sl<AuthProvider>(),
        ),
        Provider<ConnectivityService>(
          create: (_) => di.sl<ConnectivityService>(),
          dispose: (_, svc) => svc.dispose(),
        ),
      ],
      child: MaterialApp(
          title: 'KID-IA',
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const PricingPaywallPage()),
    );
  }
}
