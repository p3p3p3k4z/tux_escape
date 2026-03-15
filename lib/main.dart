import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/selection_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const TuxEscape());
}

class TuxEscape extends StatelessWidget {
  const TuxEscape({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TuxEscape',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xff1d2021), // Gruvbox Hard Dark
        colorScheme: const ColorScheme.dark(
          primary: Color(0xffb8bb26), // Gruvbox Green (Bright)
          secondary: Color(0xff8ec07c), // Gruvbox Aqua
          surface: Color(0xff3c3836), // Gruvbox Dark1
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontFamily: 'monospace', color: Color(0xffebdbb2)),
          bodyMedium: TextStyle(fontFamily: 'monospace', color: Color(0xffebdbb2)),
        ),
      ),
      home: const SelectionScreen(),
    );
  }
}
