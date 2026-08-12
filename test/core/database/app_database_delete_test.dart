import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'deleteAllWorkshopData deletes business data but preserves settings',
    () async {
      // 1. Insert dummy data into ALL tables
      await database
          .into(database.settingsTable)
          .insert(SettingsTableCompanion.insert(key: 'theme', value: 'dark'));

      final customerId = await database
          .into(database.customers)
          .insert(
            CustomersCompanion.insert(
              name: 'John Doe',
              phone: '1234567890',
              createdAt: drift.Value(DateTime.now()),
            ),
          );

      final repairId = await database
          .into(database.repairs)
          .insert(
            RepairsCompanion.insert(
              customerId: customerId,
              bikeModel: 'Toyota Corolla',
              problemDescription: 'Brakes',
              status: const drift.Value('created'),
              createdAt: drift.Value(DateTime.now()),
              updatedAt: drift.Value(DateTime.now()),
              operationType: const drift.Value('maintenance'),
            ),
          );

      await database
          .into(database.appNotifications)
          .insert(
            AppNotificationsCompanion.insert(
              title: 'Test',
              body: 'Test Body',
              type: 'test',
              createdAt: drift.Value(DateTime.now()),
            ),
          );

      // Verify data exists
      expect(await database.select(database.settingsTable).get(), isNotEmpty);
      expect(await database.select(database.customers).get(), isNotEmpty);
      expect(await database.select(database.repairs).get(), isNotEmpty);
      expect(
        await database.select(database.appNotifications).get(),
        isNotEmpty,
      );

      // 2. Call delete
      await database.deleteAllWorkshopData();

      // 3. Verify business data is gone
      expect(await database.select(database.customers).get(), isEmpty);
      expect(await database.select(database.repairs).get(), isEmpty);
      expect(await database.select(database.appNotifications).get(), isEmpty);

      // 4. Verify settings are preserved
      final settings = await database.select(database.settingsTable).get();
      expect(settings, isNotEmpty);
      expect(settings.first.key, 'theme');
      expect(settings.first.value, 'dark');
    },
  );
}
