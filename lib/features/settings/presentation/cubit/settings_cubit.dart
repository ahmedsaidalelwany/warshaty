import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warshaty/core/services/storage_service.dart';
import 'package:warshaty/features/settings/presentation/cubit/settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {

  SettingsCubit(this._storageService)
      : super(SettingsState(
          locale: Locale(_storageService.locale),
          themeMode: _storageService.themeMode,
          timeZone: _storageService.timeZone,
          isDstEnabled: _storageService.isDstEnabled,
          hijriAdjustment: _storageService.hijriAdjustment,
        ));
  final StorageService _storageService;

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
}
