import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kidia/src/app.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'injection_container.dart' as di;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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

  runApp(const MyApp());
}
