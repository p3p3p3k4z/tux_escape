import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../logic/game_controller.dart';
import '../widgets/hud_item.dart';
import '../widgets/game_over_overlay.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameController controller;
  Timer? gameTimer;
  StreamSubscription? accelerometerSubscription;

  @override
  void initState() {
    super.initState();
    controller = GameController();
    startGame();
  }

  void startGame() {
    controller.startGame();

    accelerometerSubscription = accelerometerEvents.listen((AccelerometerEvent event) {
      controller.updateTuxPosition(event.x, event.y);
    });

    gameTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      controller.updateGame();
    });
    
    // Listen to controller changes to rebuild UI
    controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  void calibrate() {
    accelerometerEvents.first.then((event) {
      controller.calibrate(event.x, event.y);
    });
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    accelerometerSubscription?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => controller.shoot(),
        child: Column(
          children: [
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  HudItem(label: "POINTS", value: controller.score.toString()),
                  HudItem(label: "LIVES", value: controller.lives.toString()),
                  HudItem(label: "DEPTH", value: controller.depth.toString()),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Text("HIGH SCORE: ${controller.highScore}", 
              style: const TextStyle(color: Colors.white24, fontSize: 10, fontFamily: 'monospace')),
            const Spacer(),
            Center(
              child: Container(
                width: controller.boxWidth,
                height: controller.boxHeight,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2),
                  color: Colors.black,
                ),
                child: Stack(
                  children: [
                    ...controller.backgroundBits.map((bit) => Positioned(
                      left: bit.x,
                      top: bit.y,
                      child: Text(bit.value, 
                        style: TextStyle(color: Colors.purple.withOpacity(0.1), fontSize: 8)),
                    )),
                    ...controller.enemies.map((e) => Positioned(left: e.x, top: e.y, child: e.build())),
                    ...controller.powerups.map((pw) => Positioned(left: pw.x, top: pw.y, child: pw.build())),
                    ...controller.projectiles.map((p) => Positioned(
                      left: p.x, top: p.y, 
                      child: Container(width: 10, height: 10, color: Colors.purpleAccent))),
                    Positioned(
                      left: controller.tuxX,
                      top: controller.tuxY,
                      child: Container(
                        width: controller.tuxSize,
                        height: controller.tuxSize,
                        decoration: BoxDecoration(
                          border: controller.isShielded ? Border.all(color: Colors.blue, width: 3) : null,
                        ),
                        child: Image.asset(
                          'assets/sprites/tux.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => const Center(child: Text("🐧")),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: controller.boxWidth / 2 - 25,
                      child: Container(width: 50, height: 5, color: Colors.purpleAccent.withOpacity(0.5)),
                    ),
                    if (controller.isGameOver) GameOverOverlay(depth: controller.depth, onRestart: controller.startGame),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: calibrate,
              child: const Text("CALIBRE", style: TextStyle(color: Colors.white38, fontSize: 10)),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
