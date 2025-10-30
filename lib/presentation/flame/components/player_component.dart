// file: lib/presentation/flame/components/player_component.dart

import 'dart:ui'; // Потрібен для lerpDouble

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame_audio/flame_audio.dart';

import '../../../domain/entities/ship.dart';
import '../../cubit/game_cubit.dart';
import '../storm_run_game.dart';
import 'bonus_component.dart';
import 'obstacle_component.dart';

// Цей компонент тепер НЕ обробляє жодних подій вводу. Він просто рухається.
class PlayerComponent extends SpriteComponent
    with HasGameReference<StormRunGame>, CollisionCallbacks {
      
  final Ship selectedShip;
  final GameCubit gameCubit;

  PlayerComponent({
    required this.gameCubit,
    required this.selectedShip,
  }) : super(size: Vector2(50, 75), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    super.onLoad();
    sprite = await Sprite.load('ship1.png');
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!game.camera.isMounted) { return; }

    print('[STEP 3: MUSCLES] Reading target: ${game.targetPlayerPositionX}, My current position: ${position.x}');

    // Єдине завдання: плавно рухатись до цілі, яку встановлює "мозок" (гра).
    // Швидкість руху до цілі залежить від характеристик корабля.
    final speedFactor = selectedShip.speed / 300; // Нормалізуємо швидкість
    position.x = lerpDouble(position.x, game.targetPlayerPositionX, (15 * speedFactor) * dt)!;
    
    // Обмеження руху, щоб не вийти за межі видимої зони.
    final visibleRect = game.camera.visibleWorldRect;
    position.x = position.x.clamp(visibleRect.left + size.x / 2, visibleRect.right - size.x / 2);
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is ObstacleComponent) {
      gameCubit.endGame('BOOM! Collision!');
    } else if (other is BonusComponent) {
      other.removeFromParent();
      FlameAudio.play('bonus_collect.mp3');
      gameCubit.addBonus();
    }
  }
}