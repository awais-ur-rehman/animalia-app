import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../../../core/storage/app_database.dart';
import '../../../shared/models/quiz.dart';

class QuizRepository {
  final AppDatabase _db;
  List<AnimalQuiz>? _cache;

  QuizRepository(this._db);

  Future<AnimalQuiz?> getForAnimal(String animalId) async {
    _cache ??= await _load();
    try {
      return _cache!.firstWhere((q) => q.animalId == animalId);
    } catch (_) {
      return null;
    }
  }

  Future<String> getAgeBand() async {
    final child = await _db.getChildProfile();
    return child?.ageBand ?? '7-9';
  }

  Future<List<dynamic>> questionsForAnimal(String animalId) async {
    final quiz = await getForAnimal(animalId);
    if (quiz == null) return const [];
    final band = await getAgeBand();
    return switch (band) {
      '4-6' => quiz.band46,
      '10-12' => quiz.band1012,
      _ => quiz.band79,
    };
  }

  Future<void> saveAttempt({
    required String animalId,
    required int scorePercent,
    required bool passed,
  }) async {
    await _db.into(_db.quizAttempts).insert(QuizAttemptsCompanion.insert(
          id: const Uuid().v4(),
          animalId: animalId,
          scorePercent: scorePercent,
          passed: passed,
          takenAt: DateTime.now(),
        ));
  }

  Future<List<QuizAttempt>> attemptsForAnimal(String animalId) =>
      _db.attemptsForAnimal(animalId);

  Future<List<AnimalQuiz>> _load() async {
    final raw = await rootBundle.loadString('assets/data/quizzes.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final list = json['quizzes'] as List? ?? [];
    return list.map((e) => AnimalQuiz.fromJson(e as Map<String, dynamic>)).toList();
  }
}
