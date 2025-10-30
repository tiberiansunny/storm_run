import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:game_storm_run/presentation/flame/storm_run_game.dart';

class BonusComponent extends CircleComponent
    with CollisionCallbacks, HasGameReference<StormRunGame> {
  final double _speed = 250;

  BonusComponent({required Vector2 position, required double radius})
    : super(
        position: position,
        radius: radius,
        paint: Paint()..color = const Color(0xFF87CEEB),
      );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += _speed * dt;

    if (position.y > game.size.y) {
      removeFromParent();
    }
  }
}
