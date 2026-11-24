import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
Future<void> main() async {
  
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    const ProviderScope(
      child: SirrahApp(),
    ),
  );
}
class SirrahApp extends StatelessWidget {
  const SirrahApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIRRAH',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text(
            'SIRRAH ARCHIVE',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}
