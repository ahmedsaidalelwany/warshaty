import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/di/injection_container.dart';
import '../core/services/storage_service.dart';
import '../core/services/backup_service.dart';
import '../core/services/datetime_service.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) => sl<SharedPreferences>());
final storageServiceProvider = Provider<StorageService>((ref) => sl<StorageService>());
final backupServiceProvider = Provider<BackupService>((ref) => sl<BackupService>());
final dateTimeServiceProvider = Provider<DateTimeService>((ref) => sl<DateTimeService>());

final timeZoneProvider = StateProvider<String>((ref) => sl<StorageService>().timeZone);
final dstEnabledProvider = StateProvider<bool>((ref) => sl<StorageService>().isDstEnabled);
final hijriAdjustmentProvider = StateProvider<int>((ref) => sl<StorageService>().hijriAdjustment);



final appLocaleProvider = StateProvider<Locale>((ref) => Locale(sl<StorageService>().locale));
final appThemeProvider = StateProvider<ThemeMode>((ref) => sl<StorageService>().themeMode);
