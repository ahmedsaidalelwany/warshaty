import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../database/app_database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(ref.watch(databaseProvider));
});

class BackupService {
  final AppDatabase _db;

  BackupService(this._db);

  Future<String?> exportBackup() async {
    final customers = await _db.select(_db.customers).get();
    final inventory = await _db.select(_db.inventory).get();
    final repairs = await _db.select(_db.repairs).get();
    final parts = await _db.select(_db.repairParts).get();
    final payments = await _db.select(_db.payments).get();
    final settings = await _db.select(_db.settingsTable).get();

    final data = {
      'version': 1,
      'exportDate': DateTime.now().toIso8601String(),
      'customers': customers.map((c) => {
        'id': c.id,
        'name': c.name,
        'phone': c.phone,
        'address': c.address,
        'notes': c.notes,
        'createdAt': c.createdAt.toIso8601String(),
      }).toList(),
      'inventory': inventory.map((i) => {
        'id': i.id,
        'name': i.name,
        'partNumber': i.partNumber,
        'quantity': i.quantity,
        'minQuantity': i.minQuantity,
        'purchasePrice': i.purchasePrice,
        'sellingPrice': i.sellingPrice,
        'notes': i.notes,
        'createdAt': i.createdAt.toIso8601String(),
      }).toList(),
      'repairs': repairs.map((r) => {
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
      }).toList(),
      'repairParts': parts.map((p) => {
        'id': p.id,
        'repairId': p.repairId,
        'partId': p.partId,
        'partName': p.partName,
        'quantity': p.quantity,
        'unitPrice': p.unitPrice,
        'totalPrice': p.totalPrice,
      }).toList(),
      'payments': payments.map((pay) => {
        'id': pay.id,
        'customerId': pay.customerId,
        'repairId': pay.repairId,
        'amount': pay.amount,
        'paymentDate': pay.paymentDate.toIso8601String(),
        'notes': pay.notes,
      }).toList(),
      'settings': settings.map((s) => {
        'key': s.key,
        'value': s.value,
      }).toList(),
    };

    final jsonStr = jsonEncode(data);
    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('${tempDir.path}/warshaty_backup_$timestamp.json');
    await file.writeAsString(jsonStr);

    final xFile = XFile(file.path);
    await Share.shareXFiles([xFile], text: 'Warshaty Backup Data');
    return file.path;
  }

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
        await _db.into(_db.customers).insert(CustomersCompanion.insert(
          id: Value(c['id']),
          name: c['name'],
          phone: c['phone'],
          address: Value(c['address']),
          notes: Value(c['notes']),
          createdAt: Value(DateTime.parse(c['createdAt'])),
        ));
      }

      // Insert inventory
      for (final i in (data['inventory'] as List)) {
        await _db.into(_db.inventory).insert(InventoryCompanion.insert(
          id: Value(i['id']),
          name: i['name'],
          partNumber: Value(i['partNumber']),
          quantity: Value(i['quantity'] ?? 0),
          minQuantity: Value(i['minQuantity'] ?? 2),
          purchasePrice: Value((i['purchasePrice'] as num).toDouble()),
          sellingPrice: Value((i['sellingPrice'] as num).toDouble()),
          notes: Value(i['notes']),
          createdAt: Value(DateTime.parse(i['createdAt'])),
        ));
      }

      // Insert repairs
      for (final r in (data['repairs'] as List)) {
        await _db.into(_db.repairs).insert(RepairsCompanion.insert(
          id: Value(r['id']),
          customerId: r['customerId'],
          bikeModel: r['bikeModel'],
          bikePlate: Value(r['bikePlate']),
          problemDescription: r['problemDescription'],
          status: Value(r['status']),
          laborCost: Value((r['laborCost'] as num).toDouble()),
          partsCost: Value((r['partsCost'] as num).toDouble()),
          totalCost: Value((r['totalCost'] as num).toDouble()),
          paidAmount: Value((r['paidAmount'] as num).toDouble()),
          remainingAmount: Value((r['remainingAmount'] as num).toDouble()),
          notes: Value(r['notes']),
          createdAt: Value(DateTime.parse(r['createdAt'])),
          updatedAt: Value(r['updatedAt'] != null ? DateTime.parse(r['updatedAt']) : null),
        ));
      }

      // Insert repair parts
      for (final p in (data['repairParts'] as List)) {
        await _db.into(_db.repairParts).insert(RepairPartsCompanion.insert(
          id: Value(p['id']),
          repairId: p['repairId'],
          partId: Value(p['partId']),
          partName: p['partName'],
          quantity: Value(p['quantity']),
          unitPrice: Value((p['unitPrice'] as num).toDouble()),
          totalPrice: Value((p['totalPrice'] as num).toDouble()),
        ));
      }

      // Insert payments
      for (final pay in (data['payments'] as List)) {
        await _db.into(_db.payments).insert(PaymentsCompanion.insert(
          id: Value(pay['id']),
          customerId: pay['customerId'],
          repairId: Value(pay['repairId']),
          amount: (pay['amount'] as num).toDouble(),
          paymentDate: Value(DateTime.parse(pay['paymentDate'])),
          notes: Value(pay['notes']),
        ));
      }

      // Insert settings
      for (final s in (data['settings'] as List)) {
        await _db.into(_db.settingsTable).insert(SettingsTableCompanion.insert(
          key: s['key'],
          value: s['value'],
        ));
      }
    });

    return true;
  }
}
