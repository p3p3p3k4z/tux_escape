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
    // Cachear recursos gráficos para evitar latencia en carga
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
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Icono estético de terminal hacker
            const Icon(Icons.terminal, color: Color(0xffb8bb26), size: 100),
            const SizedBox(height: 20),
            // Título principal del sistema
            const Text(
              'TuxEscape',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.w900,
                color: Color(0xffebdbb2),
                fontFamily: 'monospace',
                letterSpacing: -3,
              ),
            ),
            const SizedBox(height: 8),
            // Estado de operación actual (Centrado)
            const Text(
              'REPARANDO KERNEL',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                letterSpacing: 6,
                color: Color(0xffb8bb26),
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 80),
            // Acción principal: Iniciar montaje del kernel
            SizedBox(
              width: 260,
              height: 64,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const GameScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xffb8bb26),
                  foregroundColor: const Color(0xff1d2021),
                  elevation: 8,
                  shadowColor: const Color(0xffb8bb26).withOpacity(0.4),
                  shape: const BeveledRectangleBorder(),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bolt, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'MONTAR /INICIAR',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 50),
            // Logs informativos del estado de sensores
            const Text(
              "SISTEMA DE SENSORES: ACTIVO\nDISPATCH_PATCH(TAP_INPUT)",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xff928374), 
                fontSize: 11, 
                fontFamily: 'monospace', 
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
