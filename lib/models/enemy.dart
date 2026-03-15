import 'dart:math';
import 'package:flutter/material.dart';

abstract class Enemy {
  double x, y, size;
  Enemy(this.x, this.y, this.size);
  void update(double difficulty, double tx, double ty);
  Widget build();
}

class WindowsEnemy extends Enemy {
  WindowsEnemy(super.x, super.y, super.size);
  @override
  void update(double d, double tx, double ty) => y += 4 * d;
  @override
  Widget build() => Image.asset(
    'assets/sprites/windows.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (c, e, s) => Container(color: Colors.blue, width: size, height: size),
  );
}

class NvidiaEnemy extends Enemy {
  double offset = 0;
  NvidiaEnemy(super.x, super.y, super.size);
  @override
  void update(double d, double tx, double ty) {
    y += 3 * d;
    offset += 0.1 * d;
    x += sin(offset) * 5;
  }
  @override
  Widget build() => Image.asset(
    'assets/sprites/nvidia.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (c, e, s) => Container(color: Colors.green, width: size, height: size),
  );
}

class AppleEnemy extends Enemy {
  AppleEnemy(super.x, super.y, super.size);
  @override
  void update(double d, double tx, double ty) => y += 5 * d;
  @override
  Widget build() => Image.asset(
    'assets/sprites/apple.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (c, e, s) => Container(color: Colors.grey, width: size, height: size),
  );
}

class OracleEnemy extends Enemy {
  OracleEnemy(super.x, super.y, super.size);
  @override
  void update(double d, double tx, double ty) => y += 1.5 * d;
  @override
  Widget build() => Image.asset(
    'assets/sprites/oracle.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (c, e, s) => Container(color: Colors.red, width: size, height: size),
  );
}

class BlobEnemy extends Enemy {
  int life = 100;
  BlobEnemy(super.x, super.y, super.size);
  @override
  void update(double d, double tx, double ty) {
    life--;
    if (life < 0) life = 100;
  }
  @override
  Widget build() => Opacity(
    opacity: (sin(life * 0.2) + 1) / 2,
    child: Image.asset(
      'assets/sprites/blob.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (c, e, s) => Container(
        color: Colors.yellow,
        width: size,
        height: size,
        decoration: const BoxDecoration(shape: BoxShape.circle),
      ),
    ),
  );
}

class IAEnemy extends Enemy {
  IAEnemy(super.x, super.y, super.size);
  @override
  void update(double d, double tx, double ty) {
    y += 2 * d;
    if (x < tx) x += 1 * d; else x -= 1 * d;
  }
  @override
  Widget build() => Image.asset(
    'assets/sprites/robot.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (c, e, s) => Container(color: Colors.white, width: size, height: size),
  );
}
