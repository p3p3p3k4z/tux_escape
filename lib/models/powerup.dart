import 'package:flutter/material.dart';

class Powerup {
  double x, y;
  double size = 25.0;
  int type;
  Powerup(this.x, this.y, this.type);

  Widget build() {
    List<String> assets = ['debian.png', 'fedora.png', 'arch.png', 'ubuntu.png', 'mint.png'];
    return Image.asset(
      'assets/sprites/${assets[type]}',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (c, e, s) => Container(
        color: Colors.purple,
        width: size,
        height: size,
        decoration: const BoxDecoration(shape: BoxShape.circle),
      ),
    );
  }
}
