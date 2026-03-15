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
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          border: Border.fromBorderSide(BorderSide(color: Color(0xff3c3836), width: 10)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.code, color: Color(0xffd65d0e), size: 100),
            const SizedBox(height: 20),
            const Text(
              'TuxEscape',
              style: TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: Color(0xffebdbb2),
                fontFamily: 'monospace',
                letterSpacing: -2,
              ),
            ),
            const Text(
              '[ REPARANDO KERNEL_V2 ]',
              style: TextStyle(
                fontSize: 16,
                letterSpacing: 4,
                color: Color(0xfffe8019),
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 100),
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
                  backgroundColor: const Color(0xffd65d0e),
                  foregroundColor: const Color(0xff282828),
                  elevation: 5,
                  shape: const BeveledRectangleBorder(),
                ),
                child: const Text(
                  'MONTAR /INICIAR',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                ),
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              "SENSORES: ACTIVOS\nTOCA PARA DISPATCH_PATCH()",
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xff928374), fontSize: 12, fontFamily: 'monospace'),
            ),
          ],
        ),
      ),
    );
  }
}
