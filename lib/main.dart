import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/expense_controller.dart';
import 'views/home_view.dart';

void main() {
  // 1. CHECK: Ensure the Flutter binding is ready for platform calls
  // SOLVED: Prevents crashes during early initialization
  WidgetsFlutterBinding.ensureInitialized();

  // 2. CHECK: Handle synchronous framework errors (Build/Layout crashes)
  // SOLVED: Displays a professional UI instead of the default grey screen
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Framework Error caught: ${details.exception}');
  };

  // 3. CHECK: Handle asynchronous errors (Network/Database/Timer crashes)
  // SOLVED: Prevents the entire app from terminating on background failures
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Async Error caught: $error');
    // In a real app, you would send this to Sentry or Firebase Crashlytics
    return true; 
  };

  // 4. CHECK: Define global UI fallback for unexpected widget errors
  // SOLVED: Provides a consistent user experience during a crash
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 80),
                const SizedBox(height: 16),
                const Text(
                  'Application Error',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  'A technical issue occurred. Please restart the app.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                if (details.exception.toString().isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      details.exception.toString(),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Colors.red),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  };

  runApp(
    ChangeNotifierProvider(
      create: (_) => ExpenseController(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker Pro',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
      ),
      home: const HomeView(),
      debugShowCheckedModeBanner: false,
    );
  }
}