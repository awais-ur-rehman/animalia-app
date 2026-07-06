import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/app_database.dart';

class ChildRepository {
  final ApiClient _client;
  final AppDatabase _db;

  ChildRepository(this._client, this._db);

  Future<bool> saveChild({
    required String name,
    required String avatarKey,
    required String ageBand,
  }) async {
    bool synced = false;
    try {
      await _client.dio.post('/child', data: {
        'name': name,
        'avatarKey': avatarKey,
        'ageBand': ageBand,
      });
      synced = true;
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) synced = true;
    }

    await _db.saveChildProfile(ChildProfileTableCompanion(
      id: Value(const Uuid().v4()),
      name: Value(name),
      avatarKey: Value(avatarKey),
      ageBand: Value(ageBand),
    ));

    return synced;
  }
}
