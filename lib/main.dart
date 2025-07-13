import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kidia/src/app.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'injection_container.dart' as di;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final langChoice = prefs.getInt('localeChoice') ?? 0;

  Locale? startLocale;
  switch (langChoice) {
    case 1:
      startLocale = const Locale('es');
      break;
    case 2:
      startLocale = const Locale('en');
      break;
    case 3:
      startLocale = const Locale('ko');
      break;
    default:
      startLocale = null; // 0 = automático
  }

  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

  await Supabase.initialize(
      url: 'https://wkzucoessridiczxnpdx.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndrenVjb2Vzc3JpZGljenhucGR4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Mjg0MjE1MzcsImV4cCI6MjA0Mzk5NzUzN30.24NFzlxu1NfYZGdeU7AXsjV1JvA6lXE7Pp9FLmsHwm8',
      authOptions:
          const FlutterAuthClientOptions(authFlowType: AuthFlowType.pkce),
      debug: true);

  await di.init();

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('es'),
        Locale('en'),
        Locale('ko'),
      ],
      path: 'assets/lang',
      fallbackLocale: const Locale('es'),
      startLocale: startLocale,
      saveLocale: false,
      child: const MyApp(),
    ),
  );
}
