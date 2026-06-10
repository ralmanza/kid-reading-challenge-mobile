import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:mobileapp/core/theme/app_theme.dart';
import 'package:mobileapp/presentation/screens/validate_summary.dart';
import 'package:mobileapp/core/services/analytics_service.dart';
import 'package:mobileapp/data/services/api_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  ApiService().wakeUpServer();
  await AnalyticsService.instance.logAppOpened();
  
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const ValidateSummary(),
    );
  }
}
