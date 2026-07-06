import 'dart:convert';
import 'package:flutter/services.dart';
import '../../../core/storage/app_database.dart';
import '../../../shared/models/animal.dart';

class AnimalRepository {
  final AppDatabase _db;
  List<Animal>? _cache;

  AnimalRepository(this._db);

  Future<List<Animal>> getAll() async {
    _cache ??= await _loadFromAssets();
    return _cache!;
  }

  Future<List<Animal>> getByCategory(String category) async {
    final all = await getAll();
    return all.where((a) => a.category == category).toList();
  }

  Future<Animal?> getById(String id) async {
    final all = await getAll();
    try {
      return all.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<Set<String>> unlockedIds() async {
    final all = await getAll();
    final attempts = await _db.allAttempts();
    final passedIds = attempts.where((a) => a.passed).map((a) => a.animalId).toSet();

    final unlocked = <String>{};
    for (final animal in all) {
      if (animal.sequenceIndex < 3) {
        unlocked.add(animal.id);
        continue;
      }
      final prev = all.firstWhere((a) => a.sequenceIndex == animal.sequenceIndex - 1);
      if (passedIds.contains(prev.id)) unlocked.add(animal.id);
    }
    return unlocked;
  }

  Future<List<Animal>> _loadFromAssets() async {
    final raw = await rootBundle.loadString('assets/data/animals.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return (json['animals'] as List).map((e) => Animal.fromJson(e as Map<String, dynamic>)).toList();
  }
}
