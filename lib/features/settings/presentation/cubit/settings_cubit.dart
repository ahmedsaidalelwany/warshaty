import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warshaty/core/services/storage_service.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/settings/domain/usecases/delete_all_workshop_data.dart';
import 'package:warshaty/features/settings/domain/usecases/update_debt_notification_setting.dart';
import 'package:warshaty/features/settings/presentation/cubit/settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(
    this._storageService,
    this._updateDebtNotificationSetting,
    this._deleteAllWorkshopData,
  ) : super(
        SettingsState(
          locale: Locale(_storageService.locale),
          themeMode: _storageService.themeMode,
          timeZone: _storageService.timeZone,
          isDstEnabled: _storageService.isDstEnabled,
          hijriAdjustment: _storageService.hijriAdjustment,
          debtDueNotificationsEnabled:
              _storageService.debtDueNotificationsEnabled,
          lowStockNotificationsEnabled:
              _storageService.lowStockNotificationsEnabled,
          repairStatusNotificationsEnabled:
              _storageService.repairStatusNotificationsEnabled,
        ),
      );
  final StorageService _storageService;
  final UpdateDebtNotificationSetting _updateDebtNotificationSetting;
  final DeleteAllWorkshopData _deleteAllWorkshopData;

  Future<void> deleteAllWorkshopData() async {
    final result = await _deleteAllWorkshopData(NoParams());
    result.fold((failure) => throw Exception(failure.message), (_) => null);
  }

  Future<void> updateLocale(Locale locale) async {
    await _storageService.setLocale(locale.languageCode);
    emit(state.copyWith(locale: locale));
  }

  Future<void> updateThemeMode(ThemeMode themeMode) async {
    final modeString = themeMode == ThemeMode.light
        ? 'light'
        : themeMode == ThemeMode.dark
        ? 'dark'
        : 'system';
    await _storageService.setThemeMode(modeString);
    emit(state.copyWith(themeMode: themeMode));
  }

  Future<void> updateTimeZone(String timeZone) async {
    await _storageService.setTimeZone(timeZone);
    emit(state.copyWith(timeZone: timeZone));
  }

  Future<void> updateDstEnabled({required bool isEnabled}) async {
    await _storageService.setDstEnabled(isEnabled);
    emit(state.copyWith(isDstEnabled: isEnabled));
  }

  Future<void> updateHijriAdjustment(int adjustment) async {
    await _storageService.setHijriAdjustment(adjustment);
    emit(state.copyWith(hijriAdjustment: adjustment));
  }

  Future<void> updateDebtDueNotifications(bool isEnabled) async {
    await _updateDebtNotificationSetting(isEnabled);
    emit(state.copyWith(debtDueNotificationsEnabled: isEnabled));
  }

  Future<void> updateLowStockNotifications(bool isEnabled) async {
    await _storageService.setLowStockNotificationsEnabled(isEnabled);
    emit(state.copyWith(lowStockNotificationsEnabled: isEnabled));
  }

  Future<void> updateRepairStatusNotifications(bool isEnabled) async {
    await _storageService.setRepairStatusNotificationsEnabled(isEnabled);
    emit(state.copyWith(repairStatusNotificationsEnabled: isEnabled));
  }
}
