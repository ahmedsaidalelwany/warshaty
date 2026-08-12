import 'package:flutter/material.dart';
import 'package:warshaty/core/services/storage_service.dart';

class FakeStorageService implements StorageService {
  @override
  String locale = 'en';

  @override
  bool isDstEnabled = false;

  @override
  String timeZone = 'UTC';

  @override
  ThemeMode themeMode = ThemeMode.system;

  @override
  String workshopName = 'Test Workshop';

  @override
  String workshopPhone = '123';

  @override
  String workshopAddress = '123 Street';

  @override
  int hijriAdjustment = 0;

  @override
  bool debtDueNotificationsEnabled = true;

  @override
  bool lowStockNotificationsEnabled = true;

  @override
  bool repairStatusNotificationsEnabled = true;

  @override
  Future<bool> setDebtDueNotificationsEnabled(bool val) async {
    debtDueNotificationsEnabled = val;
    return true;
  }

  @override
  Future<bool> setDstEnabled(bool val) async {
    isDstEnabled = val;
    return true;
  }

  @override
  Future<bool> setHijriAdjustment(int days) async {
    hijriAdjustment = days;
    return true;
  }

  @override
  Future<bool> setLocale(String code) async {
    locale = code;
    return true;
  }

  @override
  Future<bool> setLowStockNotificationsEnabled(bool val) async {
    lowStockNotificationsEnabled = val;
    return true;
  }

  @override
  Future<bool> setRepairStatusNotificationsEnabled(bool val) async {
    repairStatusNotificationsEnabled = val;
    return true;
  }

  @override
  Future<bool> setThemeMode(String mode) async {
    return true;
  }

  @override
  Future<bool> setTimeZone(String tz) async {
    timeZone = tz;
    return true;
  }

  @override
  Future<bool> setWorkshopAddress(String val) async {
    workshopAddress = val;
    return true;
  }

  @override
  Future<void> setWorkshopInfo(
    String name,
    String phone,
    String address,
  ) async {
    workshopName = name;
    workshopPhone = phone;
    workshopAddress = address;
  }

  @override
  Future<bool> setWorkshopName(String val) async {
    workshopName = val;
    return true;
  }

  @override
  Future<bool> setWorkshopPhone(String val) async {
    workshopPhone = val;
    return true;
  }
}
