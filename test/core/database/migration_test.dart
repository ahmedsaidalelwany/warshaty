import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:warshaty/core/database/app_database.dart';

void main() {
  test(
    'migration from v1 to v2 adds barcode column and preserves data',
    () async {
      // 1. Create a raw SQLite database and setup v1 schema
      final rawDb = sqlite.sqlite3.openInMemory();

      rawDb.execute('PRAGMA user_version = 1;');

      // v1 Inventory schema (without barcode)
      rawDb.execute('''
      CREATE TABLE inventory (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL CHECK (LENGTH(name) >= 1 AND LENGTH(name) <= 150),
        part_number TEXT,
        quantity INTEGER NOT NULL DEFAULT 0,
        min_quantity INTEGER NOT NULL DEFAULT 2,
        purchase_price REAL NOT NULL DEFAULT 0,
        selling_price REAL NOT NULL DEFAULT 0,
        notes TEXT,
        created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s','now') AS INT))
      );
    ''');

      // Also create other tables just in case AppDatabase needs them to open properly
      rawDb.execute('''
      CREATE TABLE customers (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL CHECK (LENGTH(name) >= 1 AND LENGTH(name) <= 100),
        phone TEXT NOT NULL CHECK (LENGTH(phone) >= 1 AND LENGTH(phone) <= 30),
        address TEXT,
        notes TEXT,
        created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s','now') AS INT))
      );
      CREATE TABLE repairs (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL REFERENCES customers (id) ON DELETE CASCADE,
        bike_model TEXT NOT NULL,
        bike_plate TEXT,
        problem_description TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        labor_cost REAL NOT NULL DEFAULT 0,
        parts_cost REAL NOT NULL DEFAULT 0,
        total_cost REAL NOT NULL DEFAULT 0,
        paid_amount REAL NOT NULL DEFAULT 0,
        remaining_amount REAL NOT NULL DEFAULT 0,
        notes TEXT,
        created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s','now') AS INT)),
        updated_at INTEGER
      );
      CREATE TABLE repair_parts (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        repair_id INTEGER NOT NULL REFERENCES repairs (id) ON DELETE CASCADE,
        part_id INTEGER,
        part_name TEXT NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        unit_price REAL NOT NULL DEFAULT 0,
        total_price REAL NOT NULL DEFAULT 0
      );
      CREATE TABLE payments (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL REFERENCES customers (id) ON DELETE CASCADE,
        repair_id INTEGER,
        amount REAL NOT NULL,
        payment_date INTEGER NOT NULL DEFAULT (CAST(strftime('%s','now') AS INT)),
        notes TEXT
      );
      CREATE TABLE settings_table (
        key TEXT NOT NULL,
        value TEXT NOT NULL,
        PRIMARY KEY (key)
      );
    ''');

      // 2. Insert v1 data
      rawDb.execute('''
      INSERT INTO inventory (name, quantity, purchase_price, selling_price)
      VALUES 
      ('Brake Pad', 10, 15.0, 25.0),
      ('Engine Oil', 5, 20.0, 35.0),
      ('Spark Plug', 20, 5.0, 10.0);
    ''');

      // Verify raw data
      final initialRows = rawDb.select('SELECT * FROM inventory');
      expect(initialRows.length, 3);

      // 3. Open via AppDatabase (which triggers migration 1 -> 2)
      final db = AppDatabase.forTesting(NativeDatabase.opened(rawDb));

      // Trigger migration by executing a query
      final items = await db.select(db.inventory).get();

      // 4. Verify existing data survived and barcode is null
      expect(items.length, 3);

      final brakePad = items.firstWhere((i) => i.name == 'Brake Pad');
      expect(brakePad.quantity, 10);
      expect(brakePad.barcode, null);

      final engineOil = items.firstWhere((i) => i.name == 'Engine Oil');
      expect(engineOil.sellingPrice, 35.0);
      expect(engineOil.barcode, null);

      // 5. Verify database remains usable: insert new item with barcode
      final newItemId = await db
          .into(db.inventory)
          .insert(
            InventoryCompanion.insert(
              name: 'Tire',
              barcode: const Value('123456789'),
            ),
          );
      expect(newItemId, isPositive);

      final fetchedTire = await (db.select(
        db.inventory,
      )..where((t) => t.barcode.equals('123456789'))).getSingle();
      expect(fetchedTire.name, 'Tire');

      // 6. Verify Uniqueness constraint on barcode
      try {
        await db
            .into(db.inventory)
            .insert(
              InventoryCompanion.insert(
                name: 'Another Tire',
                barcode: const Value('123456789'), // duplicate
              ),
            );
        fail('Should have thrown unique constraint violation');
      } catch (e) {
        expect(e.toString().contains('UNIQUE constraint failed'), true);
      }

      await db.close();
    },
  );

  test(
    'migration from v3 to v4 adds indexes, preserves data, and optimizes queries',
    () async {
      final rawDb = sqlite.sqlite3.openInMemory();

      rawDb.execute('PRAGMA user_version = 3;');

      // v3 Schema
      rawDb.execute('''
      CREATE TABLE inventory (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL CHECK (LENGTH(name) >= 1 AND LENGTH(name) <= 150),
        part_number TEXT,
        barcode TEXT UNIQUE,
        quantity INTEGER NOT NULL DEFAULT 0,
        min_quantity INTEGER NOT NULL DEFAULT 2,
        purchase_price REAL NOT NULL DEFAULT 0,
        selling_price REAL NOT NULL DEFAULT 0,
        notes TEXT,
        created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s','now') AS INT))
      );
      CREATE TABLE customers (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL CHECK (LENGTH(name) >= 1 AND LENGTH(name) <= 100),
        phone TEXT NOT NULL CHECK (LENGTH(phone) >= 1 AND LENGTH(phone) <= 30),
        address TEXT,
        notes TEXT,
        created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s','now') AS INT))
      );
      CREATE TABLE repairs (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL REFERENCES customers (id) ON DELETE CASCADE,
        bike_model TEXT NOT NULL,
        bike_plate TEXT,
        problem_description TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        labor_cost REAL NOT NULL DEFAULT 0,
        parts_cost REAL NOT NULL DEFAULT 0,
        total_cost REAL NOT NULL DEFAULT 0,
        paid_amount REAL NOT NULL DEFAULT 0,
        remaining_amount REAL NOT NULL DEFAULT 0,
        notes TEXT,
        created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s','now') AS INT)),
        updated_at INTEGER,
        due_date INTEGER
      );
      CREATE TABLE repair_parts (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        repair_id INTEGER NOT NULL REFERENCES repairs (id) ON DELETE CASCADE,
        part_id INTEGER,
        part_name TEXT NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        unit_price REAL NOT NULL DEFAULT 0,
        total_price REAL NOT NULL DEFAULT 0
      );
      CREATE TABLE payments (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL REFERENCES customers (id) ON DELETE CASCADE,
        repair_id INTEGER,
        amount REAL NOT NULL,
        payment_date INTEGER NOT NULL DEFAULT (CAST(strftime('%s','now') AS INT)),
        notes TEXT
      );
      CREATE TABLE settings_table (
        key TEXT NOT NULL,
        value TEXT NOT NULL,
        PRIMARY KEY (key)
      );
    ''');

      // Insert v3 data
      rawDb.execute(
        "INSERT INTO customers (id, name, phone) VALUES (1, 'Test Customer', '123456')",
      );
      rawDb.execute(
        "INSERT INTO inventory (id, name, barcode) VALUES (1, 'Test Part', 'C2-BARCODE')",
      );
      rawDb.execute(
        "INSERT INTO repairs (id, customer_id, bike_model, problem_description, status, due_date) VALUES (1, 1, 'Yamaha', 'Fix it', 'pending', 1700000000)",
      );
      rawDb.execute(
        "INSERT INTO repair_parts (id, repair_id, part_id, part_name) VALUES (1, 1, 1, 'Test Part')",
      );
      rawDb.execute(
        'INSERT INTO payments (id, customer_id, repair_id, amount) VALUES (1, 1, 1, 100)',
      );

      // Open via AppDatabase (triggers migration 3 -> 4)
      final db = AppDatabase.forTesting(NativeDatabase.opened(rawDb));

      // Trigger migration by executing a query
      await db.select(db.customers).get();

      // 1. Verify data survives
      final customers = await db.select(db.customers).get();
      expect(customers.length, 1);
      expect(customers.first.name, 'Test Customer');

      final repairs = await db.select(db.repairs).get();
      expect(repairs.length, 1);
      expect(
        repairs.first.dueDate?.millisecondsSinceEpoch,
        1700000000000,
      ); // Drift returns DateTime from unix epoch seconds

      final payments = await db.select(db.payments).get();
      expect(payments.length, 1);
      expect(payments.first.amount, 100);

      final parts = await db.select(db.repairParts).get();
      expect(parts.length, 1);
      expect(parts.first.partName, 'Test Part');

      final inventory = await db.select(db.inventory).get();
      expect(inventory.length, 1);
      expect(inventory.first.barcode, 'C2-BARCODE');

      // 2. Verify C2 barcode uniqueness survives
      try {
        await db
            .into(db.inventory)
            .insert(
              InventoryCompanion.insert(
                name: 'Another Part',
                barcode: const Value('C2-BARCODE'), // duplicate
              ),
            );
        fail('Should have thrown unique constraint violation');
      } catch (e) {
        expect(e.toString().contains('UNIQUE constraint failed'), true);
      }

      // 3. Verify EXPLAIN QUERY PLAN demonstrates usefulness of indexes

      // idx_repairs_customer
      final explainRepairsCustomer = rawDb.select(
        'EXPLAIN QUERY PLAN SELECT * FROM repairs WHERE customer_id = 1',
      );
      expect(
        explainRepairsCustomer.any(
          (row) => row['detail'].toString().contains(
            'USING INDEX idx_repairs_customer',
          ),
        ),
        true,
      );

      // idx_repairs_status_created
      final explainRepairsStatus = rawDb.select(
        "EXPLAIN QUERY PLAN SELECT * FROM repairs WHERE status = 'pending' ORDER BY created_at",
      );
      expect(
        explainRepairsStatus.any(
          (row) => row['detail'].toString().contains(
            'USING INDEX idx_repairs_status_created',
          ),
        ),
        true,
      );

      // idx_payments_customer
      final explainPaymentsCustomer = rawDb.select(
        'EXPLAIN QUERY PLAN SELECT * FROM payments WHERE customer_id = 1',
      );
      expect(
        explainPaymentsCustomer.any(
          (row) => row['detail'].toString().contains(
            'USING INDEX idx_payments_customer',
          ),
        ),
        true,
      );

      // idx_payments_date
      final explainPaymentsDate = rawDb.select(
        'EXPLAIN QUERY PLAN SELECT * FROM payments WHERE payment_date >= 1000 AND payment_date < 2000',
      );
      expect(
        explainPaymentsDate.any(
          (row) => row['detail'].toString().contains(
            'USING INDEX idx_payments_date',
          ),
        ),
        true,
      );

      // idx_repair_parts_repair
      final explainRepairPartsRepair = rawDb.select(
        'EXPLAIN QUERY PLAN SELECT * FROM repair_parts WHERE repair_id = 1',
      );
      expect(
        explainRepairPartsRepair.any(
          (row) => row['detail'].toString().contains(
            'USING INDEX idx_repair_parts_repair',
          ),
        ),
        true,
      );

      // idx_repair_parts_part
      final explainRepairPartsPart = rawDb.select(
        'EXPLAIN QUERY PLAN SELECT * FROM repair_parts WHERE part_id = 1',
      );
      expect(
        explainRepairPartsPart.any(
          (row) => row['detail'].toString().contains(
            'USING INDEX idx_repair_parts_part',
          ),
        ),
        true,
      );

      await db.close();
    },
  );
}
