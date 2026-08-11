import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:warshaty/core/database/app_database.dart';

void main() {
  test('migration from v1 to v2 adds barcode column and preserves data', () async {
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
    final newItemId = await db.into(db.inventory).insert(
      InventoryCompanion.insert(
        name: 'Tire',
        barcode: const Value('123456789'),
      ),
    );
    expect(newItemId, isPositive);
    
    final fetchedTire = await (db.select(db.inventory)..where((t) => t.barcode.equals('123456789'))).getSingle();
    expect(fetchedTire.name, 'Tire');
    
    // 6. Verify Uniqueness constraint on barcode
    try {
      await db.into(db.inventory).insert(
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
  });
}
