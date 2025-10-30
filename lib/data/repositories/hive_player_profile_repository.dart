import 'package:game_storm_run/domain/entities/player_profile.dart';
import 'package:game_storm_run/domain/enums/control_type.dart';
import 'package:game_storm_run/domain/repositories/player_profile_repository.dart';
import 'package:hive/hive.dart';

class HivePlayerProfileRepository implements PlayerProfileRepository {
  @override
  Future<PlayerProfile?> getPlayerProfile(String id) async {
    final box = await Hive.openBox('playerProfile');
    final data = box.get(id);

    if (data != null) {
      final id = data['id'] as String;
      final knots = data['knots'] as int;
      final controlTypeString = data['controlType'] as String? ?? 'tilt';
      final controlType = ControlType.values.firstWhere(
        (e) => e.name == controlTypeString,
        orElse: () => ControlType.tilt,
      );
      final profile = PlayerProfile(
        id: id,
        knots: knots,
        controlType: controlType,
      );
      return profile;
    }

    return null;
  }

  @override
  Future<void> savePlayerProfile(PlayerProfile profile) async {
    final box = await Hive.openBox('playerProfile');
    final profileData = {
      'id': profile.id, 
      'knots': profile.knots,
      'controlType' : profile.controlType.name
    };

    await box.put(profile.id, profileData);
  }
}
