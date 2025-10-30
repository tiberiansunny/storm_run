import 'package:game_storm_run/domain/enums/control_type.dart';

class PlayerProfile {
  final String id;
  final int knots;
  final ControlType controlType;

  PlayerProfile({
    required this.id,
    required this.knots,
    this.controlType = ControlType.tilt
  }); 
}