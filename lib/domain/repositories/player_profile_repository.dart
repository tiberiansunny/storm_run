import '../entities/player_profile.dart';

abstract class PlayerProfileRepository {
  Future<void> savePlayerProfile(PlayerProfile profile);
  Future<PlayerProfile?> getPlayerProfile(String id);
}