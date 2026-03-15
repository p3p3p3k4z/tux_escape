import 'package:flutter/material.dart';
import 'game_screen.dart';

class SelectionScreen extends StatefulWidget {
  const SelectionScreen({super.key});

  @override
  State<SelectionScreen> createState() => _SelectionScreenState();
}

class _SelectionScreenState extends State<SelectionScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Precache all sprites
    final sprites = [
      'tux.png', 'windows.png', 'nvidia.png', 'apple.png', 'oracle.png',
      'blob.png', 'robot.png', 'debian.png', 'fedora.png', 'arch.png',
      'ubuntu.png', 'mint.png'
    ];
    for (var sprite in sprites) {
      precacheImage(AssetImage('assets/sprites/$sprite'), context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'TuxEscape',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.purpleAccent,
                fontFamily: 'monospace',
              ),
            ),
            const Text(
              'KERNEL REPAIR EDITION',
              style: TextStyle(
                fontSize: 16,
                letterSpacing: 4,
                color: Colors.white70,
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 80),
            SizedBox(
              width: 250,
              height: 60,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const GameScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                ),
                child: const Text(
                  'INICIAR',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
