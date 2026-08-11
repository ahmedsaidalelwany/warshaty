import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class SettingsState extends Equatable {
  final Locale locale;
  final ThemeMode themeMode;
  final String timeZone;
  final bool isDstEnabled;
  final int hijriAdjustment;

  const SettingsState({
    required this.locale,
    required this.themeMode,
    required this.timeZone,
    required this.isDstEnabled,
    required this.hijriAdjustment,
  });

  SettingsState copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    String? timeZone,
    bool? isDstEnabled,
    int? hijriAdjustment,
  }) {
    return SettingsState(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      timeZone: timeZone ?? this.timeZone,
      isDstEnabled: isDstEnabled ?? this.isDstEnabled,
      hijriAdjustment: hijriAdjustment ?? this.hijriAdjustment,
    );
  }

  @override
  List<Object> get props => [locale, themeMode, timeZone, isDstEnabled, hijriAdjustment];
}
