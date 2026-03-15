import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

import '../models/enemy.dart';
import '../models/powerup.dart';
import '../models/projectile.dart';
import '../models/binary_bit.dart';

class GameController extends ChangeNotifier {
  // Game states
  bool isGameOver = false;
  int score = 0;
  int lives = 3;
  int depth = 1;
  int highScore = 0;

  // Character positions
  double tuxX = 0;
  double tuxY = 0;
  double tuxSize = 30.0;
  bool isShielded = false;
  bool isShootingEnabled = false;
  double speedMultiplier = 1.0;
  double inertiaX = 0;
  double inertiaY = 0;

  // Calibration
  double offsetX = 0;
  double offsetY = 0;

  // Game area constraints
  double boxWidth = 300.0;
  double boxHeight = 400.0;

  // Entities & Pooling
  List<Enemy> enemies = [];
  List<Powerup> powerups = [];
  List<Projectile> projectiles = [];
  final List<Projectile> projectilePool = [];

  // Parallax Background
  List<BinaryBit> backgroundBits = [];

  // Spawning logic
  int frameCount = 0;
  double baseSpawnRate = 60;

  // Audio
  final AudioPlayer audioPlayer = AudioPlayer();

  GameController() {
    loadHighScore();
    initParallax();
  }

  void initParallax() {
    Random r = Random();
    backgroundBits.clear();
    for (int i = 0; i < 50; i++) {
      backgroundBits.add(BinaryBit(
        r.nextDouble() * 300,
        r.nextDouble() * 400,
        r.nextDouble() * 2 + 1,
        r.nextInt(2).toString(),
      ));
    }
  }

  Future<void> loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    highScore = prefs.getInt('high_score') ?? 0;
    notifyListeners();
  }

  Future<void> saveHighScore() async {
    if (depth > highScore) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('high_score', depth);
      highScore = depth;
      notifyListeners();
    }
  }

  void playSound(String fileName) async {
    try {
      await audioPlayer.play(AssetSource('audio/$fileName'));
    } catch (e) {
      // Audio errors are ignored
    }
  }

  void startGame() {
    tuxX = boxWidth / 2 - tuxSize / 2;
    tuxY = boxHeight / 2 - tuxSize / 2;
    lives = 3;
    score = 0;
    depth = 1;
    isGameOver = false;
    isShielded = false;
    isShootingEnabled = false;
    speedMultiplier = 1.0;
    enemies.clear();
    powerups.clear();
    projectiles.clear();
    notifyListeners();
  }

  void updateTuxPosition(double eventX, double eventY) {
    if (isGameOver) return;

    double sens = 2.5 * speedMultiplier;
    double adjustedX = eventX - offsetX;
    double adjustedY = eventY - offsetY;

    if (speedMultiplier > 1.0) {
      inertiaX = (inertiaX - adjustedX * 0.5).clamp(-sens * 4, sens * 4);
      inertiaY = (inertiaY + adjustedY * 0.5).clamp(-sens * 4, sens * 4);
      tuxX += inertiaX;
      tuxY += inertiaY;
    } else {
      tuxX -= adjustedX * sens;
      tuxY += adjustedY * sens;
    }

    tuxX = tuxX.clamp(0.0, boxWidth - tuxSize);
    tuxY = tuxY.clamp(0.0, boxHeight - tuxSize);
    notifyListeners();
  }

  void updateGame() {
    if (isGameOver) return;

    frameCount++;
    
    // Parallax update
    for (var bit in backgroundBits) {
      bit.y += bit.speed;
      if (bit.y > 400) bit.y = -10;
    }

    double difficultyFactor = 1.0 + (depth * 0.05);
    double currentSpawnRate = (baseSpawnRate / difficultyFactor).clamp(10, 60);

    if (frameCount % currentSpawnRate.toInt() == 0) spawnEnemy();
    if (frameCount % 300 == 0) spawnPowerup();

    // Move Projectiles
    for (var p in List.from(projectiles)) {
      p.y -= 10;
      if (p.y < 0) {
        projectiles.remove(p);
        projectilePool.add(p);
      }
    }

    // Move Enemies
    for (var e in List.from(enemies)) {
      e.update(difficultyFactor, tuxX, tuxY);
      if (e.y > boxHeight || e.x < -50 || e.x > boxWidth + 50) {
        enemies.remove(e);
      }

      if (Rect.fromLTWH(tuxX, tuxY, tuxSize, tuxSize)
          .overlaps(Rect.fromLTWH(e.x, e.y, e.size, e.size))) {
        if (isShielded) {
          isShielded = false;
          enemies.remove(e);
          playSound('shield_break.wav');
        } else {
          lives--;
          enemies.remove(e);
          playSound('hit.wav');
          if (lives <= 0) {
            isGameOver = true;
            saveHighScore();
            playSound('game_over.wav');
          }
        }
      }

      for (var p in List.from(projectiles)) {
        if (Rect.fromLTWH(e.x, e.y, e.size, e.size)
            .overlaps(Rect.fromLTWH(p.x, p.y, 10, 10))) {
          enemies.remove(e);
          projectiles.remove(p);
          projectilePool.add(p);
          score += 10;
          playSound('enemy_die.wav');
          break;
        }
      }
    }

    // Move Powerups
    for (var pw in List.from(powerups)) {
      pw.y += 2 * difficultyFactor;
      if (pw.y > boxHeight) powerups.remove(pw);

      if (Rect.fromLTWH(tuxX, tuxY, tuxSize, tuxSize)
          .overlaps(Rect.fromLTWH(pw.x, pw.y, pw.size, pw.size))) {
        applyPowerup(pw.type);
        powerups.remove(pw);
        playSound('powerup.wav');
      }
    }

    if (tuxY >= boxHeight - tuxSize - 5 && tuxX > boxWidth / 2 - 30 && tuxX < boxWidth / 2 + 30) {
      nextLevel();
    }
    notifyListeners();
  }

  void nextLevel() {
    depth++;
    score += 100;
    tuxY = 10;
    playSound('level_up.wav');
    if (depth > 50) {
      boxWidth = (300 - (depth - 50) * 2).clamp(150, 300).toDouble();
    }
  }

  void spawnEnemy() {
    Random r = Random();
    int type = r.nextInt(6);
    double x = r.nextDouble() * (boxWidth - 30);
    double size = 20.0 + (depth * 0.5).clamp(0, 30);

    switch (type) {
      case 0: enemies.add(WindowsEnemy(x, -50, size)); break;
      case 1: enemies.add(NvidiaEnemy(x, -50, size)); break;
      case 2: enemies.add(AppleEnemy(r.nextBool() ? 0 : boxWidth - 30, -50, size)); break;
      case 3: enemies.add(OracleEnemy(x, -50, size * 1.5)); break;
      case 4: enemies.add(BlobEnemy(r.nextDouble() * boxWidth, r.nextDouble() * boxHeight, size)); break;
      case 5: enemies.add(IAEnemy(x, -50, size)); break;
    }
  }

  void spawnPowerup() {
    Random r = Random();
    int type = r.nextInt(5);
    double x = r.nextDouble() * (boxWidth - 30);
    powerups.add(Powerup(x, -50, type));
  }

  void applyPowerup(int type) {
    switch (type) {
      case 0: isShielded = true; break;
      case 1: isShootingEnabled = true; break;
      case 2: speedMultiplier = 1.5; break;
      case 3: useUbuntuPower(); break;
      case 4: lives = (lives + 1).clamp(0, 5); break;
    }
  }

  void useUbuntuPower() {
    enemies.clear();
  }

  void shoot() {
    if (isShootingEnabled && !isGameOver) {
      if (projectilePool.isNotEmpty) {
        var p = projectilePool.removeLast();
        p.x = tuxX + tuxSize / 2 - 5;
        p.y = tuxY;
        projectiles.add(p);
      } else {
        projectiles.add(Projectile(tuxX + tuxSize / 2 - 5, tuxY));
      }
      playSound('shoot.wav');
    }
    notifyListeners();
  }

  void calibrate(double x, double y) {
    offsetX = x;
    offsetY = y;
    notifyListeners();
  }

  @override
  void dispose() {
    audioPlayer.dispose();
    super.dispose();
  }
}
