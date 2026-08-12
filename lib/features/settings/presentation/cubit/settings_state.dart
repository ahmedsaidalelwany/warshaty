import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class SettingsState extends Equatable {
  const SettingsState({
    required this.locale,
    required this.themeMode,
    required this.timeZone,
    required this.isDstEnabled,
    required this.hijriAdjustment,
    required this.debtDueNotificationsEnabled,
    required this.lowStockNotificationsEnabled,
    required this.repairStatusNotificationsEnabled,
  });
  final Locale locale;
  final ThemeMode themeMode;
  final String timeZone;
  final bool isDstEnabled;
  final int hijriAdjustment;
  final bool debtDueNotificationsEnabled;
  final bool lowStockNotificationsEnabled;
  final bool repairStatusNotificationsEnabled;

  SettingsState copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    String? timeZone,
    bool? isDstEnabled,
    int? hijriAdjustment,
    bool? debtDueNotificationsEnabled,
    bool? lowStockNotificationsEnabled,
    bool? repairStatusNotificationsEnabled,
  }) {
    return SettingsState(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      timeZone: timeZone ?? this.timeZone,
      isDstEnabled: isDstEnabled ?? this.isDstEnabled,
      hijriAdjustment: hijriAdjustment ?? this.hijriAdjustment,
      debtDueNotificationsEnabled:
          debtDueNotificationsEnabled ?? this.debtDueNotificationsEnabled,
      lowStockNotificationsEnabled:
          lowStockNotificationsEnabled ?? this.lowStockNotificationsEnabled,
      repairStatusNotificationsEnabled:
          repairStatusNotificationsEnabled ??
          this.repairStatusNotificationsEnabled,
    );
  }

  @override
  List<Object> get props => [
    locale,
    themeMode,
    timeZone,
    isDstEnabled,
    hijriAdjustment,
    debtDueNotificationsEnabled,
    lowStockNotificationsEnabled,
    repairStatusNotificationsEnabled,
  ];
}
