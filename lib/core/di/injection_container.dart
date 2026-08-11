import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/app_database.dart';
import '../services/backup_service.dart';
import '../services/datetime_service.dart';
import '../services/storage_service.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  
  sl.registerLazySingleton(() => AppDatabase());

  //! Core Services
  sl.registerLazySingleton<StorageService>(() => StorageServiceImpl(sl()));
  
  sl.registerLazySingleton<DateTimeService>(() {
    final storage = sl<StorageService>();
    return DateTimeServiceImpl(
      timeZone: storage.timeZone,
      isDstEnabled: storage.isDstEnabled,
      locale: storage.locale,
      hijriAdjustment: storage.hijriAdjustment,
    );
  });

  sl.registerLazySingleton<BackupService>(() => BackupServiceImpl(sl()));

  //! Features
  // initCustomersFeature();
  // initInventoryFeature();
  // initRepairsFeature();
  // initDebtsFeature();
  // initDashboardFeature();
  // initSettingsFeature();
}
