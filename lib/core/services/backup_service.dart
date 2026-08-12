import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:warshaty/core/database/app_database.dart';

abstract class BackupService {
  Future<String?> exportBackup();
  Future<bool> importBackup();
  Future<Map<String, dynamic>> generateBackupData();
  Future<void> restoreFromData(Map<String, dynamic> data);
}

class BackupServiceImpl implements BackupService {
  BackupServiceImpl(this._db);
  final AppDatabase _db;

  @override
  Future<Map<String, dynamic>> generateBackupData() async {
    final customers = await _db.select(_db.customers).get();
    final inventory = await _db.select(_db.inventory).get();
    final repairs = await _db.select(_db.repairs).get();
    final parts = await _db.select(_db.repairParts).get();
    final payments = await _db.select(_db.payments).get();
    final settings = await _db.select(_db.settingsTable).get();

    final data = {
      'version': 1,
      'exportDate': DateTime.now().toIso8601String(),
      'customers': customers
          .map(
            (c) => {
              'id': c.id,
              'name': c.name,
              'phone': c.phone,
              'address': c.address,
              'notes': c.notes,
              'createdAt': c.createdAt.toIso8601String(),
            },
          )
          .toList(),
      'inventory': inventory
          .map(
            (i) => {
              'id': i.id,
              'name': i.name,
              'partNumber': i.partNumber,
              'quantity': i.quantity,
              'minQuantity': i.minQuantity,
              'purchasePrice': i.purchasePrice,
              'sellingPrice': i.sellingPrice,
              'notes': i.notes,
              'createdAt': i.createdAt.toIso8601String(),
            },
          )
          .toList(),
      'repairs': repairs
          .map(
            (r) => {
              'id': r.id,
              'customerId': r.customerId,
              'bikeModel': r.bikeModel,
              'bikePlate': r.bikePlate,
              'problemDescription': r.problemDescription,
              'status': r.status,
              'laborCost': r.laborCost,
              'partsCost': r.partsCost,
              'totalCost': r.totalCost,
              'paidAmount': r.paidAmount,
              'remainingAmount': r.remainingAmount,
              'notes': r.notes,
              'createdAt': r.createdAt.toIso8601String(),
              'updatedAt': r.updatedAt?.toIso8601String(),
            },
          )
          .toList(),
      'repairParts': parts
          .map(
            (p) => {
              'id': p.id,
              'repairId': p.repairId,
              'partId': p.partId,
              'partName': p.partName,
              'quantity': p.quantity,
              'unitPrice': p.unitPrice,
              'totalPrice': p.totalPrice,
            },
          )
          .toList(),
      'payments': payments
          .map(
            (pay) => {
              'id': pay.id,
              'customerId': pay.customerId,
              'repairId': pay.repairId,
              'amount': pay.amount,
              'paymentDate': pay.paymentDate.toIso8601String(),
              'notes': pay.notes,
            },
          )
          .toList(),
      'settings': settings
          .map((s) => {'key': s.key, 'value': s.value})
          .toList(),
    };

    return data;
  }

  @override
  Future<String?> exportBackup() async {
    final data = await generateBackupData();

    final jsonStr = jsonEncode(data);
    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('${tempDir.path}/warshaty_backup_$timestamp.json');
    await file.writeAsString(jsonStr);

    final xFile = XFile(file.path);
    await Share.shareXFiles([xFile], text: 'Warshaty Backup Data');
    return file.path;
  }

  @override
  Future<bool> importBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result == null || result.files.single.path == null) {
      return false;
    }

    final file = File(result.files.single.path!);
    final content = await file.readAsString();
    final data = jsonDecode(content) as Map<String, dynamic>;

    if (data['version'] == null) {
      throw Exception('Invalid backup file');
    }

    await restoreFromData(data);
    return true;
  }

  @override
  Future<void> restoreFromData(Map<String, dynamic> data) async {
    await _db.transaction(() async {
      // Clear existing
      await _db.delete(_db.repairParts).go();
      await _db.delete(_db.repairs).go();
      await _db.delete(_db.payments).go();
      await _db.delete(_db.customers).go();
      await _db.delete(_db.inventory).go();
      await _db.delete(_db.settingsTable).go();

      // Insert customers
      for (final c in (data['customers'] as List)) {
        await _db
            .into(_db.customers)
            .insert(
              CustomersCompanion.insert(
                id: Value(c['id'] as int),
                name: c['name'] as String,
                phone: c['phone'] as String,
                address: Value(c['address'] as String?),
                notes: Value(c['notes'] as String?),
                createdAt: Value(DateTime.parse(c['createdAt'] as String)),
              ),
            );
      }

      // Insert inventory
      for (final i in (data['inventory'] as List)) {
        await _db
            .into(_db.inventory)
            .insert(
              InventoryCompanion.insert(
                id: Value(i['id'] as int),
                name: i['name'] as String,
                partNumber: Value(i['partNumber'] as String?),
                quantity: Value((i['quantity'] as int?) ?? 0),
                minQuantity: Value((i['minQuantity'] as int?) ?? 2),
                purchasePrice: Value((i['purchasePrice'] as num).toDouble()),
                sellingPrice: Value((i['sellingPrice'] as num).toDouble()),
                notes: Value(i['notes'] as String?),
                createdAt: Value(DateTime.parse(i['createdAt'] as String)),
              ),
            );
      }

      // Insert repairs
      for (final r in (data['repairs'] as List)) {
        await _db
            .into(_db.repairs)
            .insert(
              RepairsCompanion.insert(
                id: Value(r['id'] as int),
                customerId: r['customerId'] as int,
                bikeModel: r['bikeModel'] as String,
                bikePlate: Value(r['bikePlate'] as String?),
                problemDescription: r['problemDescription'] as String,
                status: Value(r['status'] as String),
                laborCost: Value((r['laborCost'] as num).toDouble()),
                partsCost: Value((r['partsCost'] as num).toDouble()),
                totalCost: Value((r['totalCost'] as num).toDouble()),
                paidAmount: Value((r['paidAmount'] as num).toDouble()),
                remainingAmount: Value(
                  (r['remainingAmount'] as num).toDouble(),
                ),
                notes: Value(r['notes'] as String?),
                createdAt: Value(DateTime.parse(r['createdAt'] as String)),
                updatedAt: Value(
                  r['updatedAt'] != null
                      ? DateTime.parse(r['updatedAt'] as String)
                      : null,
                ),
              ),
            );
      }

      // Insert repair parts
      for (final p in (data['repairParts'] as List)) {
        await _db
            .into(_db.repairParts)
            .insert(
              RepairPartsCompanion.insert(
                id: Value(p['id'] as int),
                repairId: p['repairId'] as int,
                partId: Value(p['partId'] as int?),
                partName: p['partName'] as String,
                quantity: Value(p['quantity'] as int),
                unitPrice: Value((p['unitPrice'] as num).toDouble()),
                totalPrice: Value((p['totalPrice'] as num).toDouble()),
              ),
            );
      }

      // Insert payments
      for (final pay in (data['payments'] as List)) {
        await _db
            .into(_db.payments)
            .insert(
              PaymentsCompanion.insert(
                id: Value(pay['id'] as int),
                customerId: pay['customerId'] as int,
                repairId: Value(pay['repairId'] as int?),
                amount: (pay['amount'] as num).toDouble(),
                paymentDate: Value(
                  DateTime.parse(pay['paymentDate'] as String),
                ),
                notes: Value(pay['notes'] as String?),
              ),
            );
      }

      // Insert settings
      for (final s in (data['settings'] as List)) {
        await _db
            .into(_db.settingsTable)
            .insert(
              SettingsTableCompanion.insert(
                key: s['key'] as String,
                value: s['value'] as String,
              ),
            );
      }
    });
  }
}
