import '../../../core/network/api_client.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../shared/models/animal.dart';
import '../../library/data/animal_repository.dart';

class ProfileStats {
  final String? name;
  final String? avatarKey;
  final String? ageBand;
  final int unlocked;
  final int total;
  final int avgScore;
  final List<Animal> credits;

  const ProfileStats({
    required this.name,
    required this.avatarKey,
    required this.ageBand,
    required this.unlocked,
    required this.total,
    required this.avgScore,
    required this.credits,
  });
}

class ProfileRepository {
  final ApiClient _client;
  final AppDatabase _db;
  final SecureStorage _storage;
  final AnimalRepository _animalRepo;

  ProfileRepository(this._client, this._db, this._storage, this._animalRepo);

  Future<ProfileStats> loadStats() async {
    final child = await _db.getChildProfile();
    final attempts = await _db.allAttempts();
    final all = await _animalRepo.getAll();

    final passedIds = attempts.where((a) => a.passed).map((a) => a.animalId).toSet();
    final avg = attempts.isEmpty
        ? 0
        : (attempts.map((a) => a.scorePercent).reduce((a, b) => a + b) / attempts.length).round();

    return ProfileStats(
      name: child?.name,
      avatarKey: child?.avatarKey,
      ageBand: child?.ageBand,
      unlocked: passedIds.length,
      total: all.length,
      avgScore: avg,
      credits: all,
    );
  }

  Future<void> logout() async {
    await _storage.clear();
    await _db.delete(_db.childProfileTable).go();
  }

  Future<void> deleteAccount() async {
    await _client.dio.delete('/auth/me');
    await _storage.clear();
    await _db.delete(_db.childProfileTable).go();
    await _db.delete(_db.quizAttempts).go();
  }
}
