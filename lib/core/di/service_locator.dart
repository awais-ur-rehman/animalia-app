import 'package:get_it/get_it.dart';
import '../network/api_client.dart';
import '../storage/app_database.dart';
import '../storage/secure_storage.dart';

final sl = GetIt.instance;

void setupDependencies() {
  sl.registerLazySingleton<SecureStorage>(() => SecureStorage());
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());
  sl.registerLazySingleton<ApiClient>(() => ApiClient(sl<SecureStorage>()));
}
