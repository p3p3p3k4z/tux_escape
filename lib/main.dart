import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/selection_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const TuxEscapeApp());
}

class TuxEscapeApp extends StatelessWidget {
  const TuxEscapeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TuxEscape - Kernel Repair',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.purple,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white, fontFamily: 'monospace'),
          bodyMedium: TextStyle(color: Colors.white, fontFamily: 'monospace'),
          displayLarge: TextStyle(
            color: Colors.purpleAccent,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
      ),
      home: const SelectionScreen(),
    );
  }
}
