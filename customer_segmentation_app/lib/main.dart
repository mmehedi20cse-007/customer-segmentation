import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/predict_screen.dart';
import 'screens/segments_screen.dart';
import 'screens/history_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/batch_upload_screen.dart';
import 'screens/comparison_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => AuthProvider(),
      child: const CustomerSegmentationApp(),
    ),
  );
}

class CustomerSegmentationApp extends StatelessWidget {
  const CustomerSegmentationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return MaterialApp(
          title: 'Customer Segmentation',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
            useMaterial3: true,
          ),
          debugShowCheckedModeBanner: false,
          initialRoute: authProvider.isAuthenticated ? '/home' : '/login',
          routes: {
            '/login': (context) => const LoginScreen(),
            '/signup': (context) => const SignupScreen(),
            '/home': (context) => const HomeScreen(),
            '/predict': (context) => const PredictScreen(),
            '/segments': (context) => const SegmentsScreen(),
            '/history': (context) => const HistoryScreen(),
            '/analytics': (context) => const AnalyticsScreen(),
            '/settings': (context) => const SettingsScreen(),
            '/batch': (context) => const BatchUploadScreen(),
            '/compare': (context) => const ComparisonScreen(),
          },
        );
      },
    );
  }
}
