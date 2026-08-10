import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage_service.dart';

/// Global application state providers.
///
/// Extracted from main.dart to avoid circular imports (e.g., settings_screen
/// importing main.dart) and to centralize dependency injection.

final appLocaleProvider = StateProvider<Locale>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return Locale(storage.locale);
});

final appThemeProvider = StateProvider<ThemeMode>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return storage.themeMode;
});
