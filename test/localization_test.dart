import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/features/repairs/domain/entities/operation_type.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/l10n/app_localizations.dart';

// Helper widget to provide l10n context easily
class TestApp extends StatelessWidget {
  final Locale locale;
  final Widget child;

  const TestApp({super.key, required this.locale, required this.child});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) {
            return child;
          },
        ),
      ),
    );
  }
}

void main() {
  group('Localization Structural Tests', () {
    test('ARB Key and Placeholder Parity', () {
      final enFile = File('lib/l10n/app_en.arb');
      final arFile = File('lib/l10n/app_ar.arb');

      final enJson =
          jsonDecode(enFile.readAsStringSync()) as Map<String, dynamic>;
      final arJson =
          jsonDecode(arFile.readAsStringSync()) as Map<String, dynamic>;

      final enKeys = enJson.keys.where((k) => !k.startsWith('@')).toSet();
      final arKeys = arJson.keys.where((k) => !k.startsWith('@')).toSet();

      expect(
        enKeys.difference(arKeys),
        isEmpty,
        reason: 'Keys in EN missing in AR',
      );
      expect(
        arKeys.difference(enKeys),
        isEmpty,
        reason: 'Keys in AR missing in EN',
      );

      final placeholderRegex = RegExp(r'\{([^}]+)\}');
      for (final key in enKeys) {
        final enMatches = placeholderRegex
            .allMatches(enJson[key].toString())
            .map((m) => m.group(1))
            .toSet();
        final arMatches = placeholderRegex
            .allMatches(arJson[key].toString())
            .map((m) => m.group(1))
            .toSet();
        expect(
          enMatches,
          equals(arMatches),
          reason: 'Placeholders mismatch for key: $key',
        );
      }
    });
  });

  group('Runtime Formatting & Dynamic Strings', () {
    testWidgets('OperationType localization', (WidgetTester tester) async {
      await tester.pumpWidget(
        TestApp(
          locale: const Locale('en'),
          child: Builder(
            builder: (context) {
              return Column(
                children: [
                  Text(context.l10n.operationMaintenance),
                  Text(context.l10n.operationSparePartSale),
                  Text(context.l10n.operationOilChange),
                ],
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Maintenance'), findsOneWidget);
      expect(find.text('Spare Part Sale'), findsOneWidget);
      expect(find.text('Oil Change'), findsOneWidget);

      await tester.pumpWidget(
        TestApp(
          locale: const Locale('ar'),
          child: Builder(
            builder: (context) {
              return Column(
                children: [
                  Text(context.l10n.operationMaintenance),
                  Text(context.l10n.operationSparePartSale),
                  Text(context.l10n.operationOilChange),
                ],
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('صيانة'), findsOneWidget);
      expect(find.text('بيع قطعة غيار'), findsOneWidget);
      expect(find.text('تغيير زيت'), findsOneWidget);
    });

    testWidgets('Currency Formatting', (WidgetTester tester) async {
      await tester.pumpWidget(
        TestApp(
          locale: const Locale('en'),
          child: Builder(
            builder: (context) {
              return Text('100 ${context.l10n.currency}');
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('100 EGP'), findsOneWidget);

      await tester.pumpWidget(
        TestApp(
          locale: const Locale('ar'),
          child: Builder(
            builder: (context) {
              return Text('100 ${context.l10n.currency}');
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('100 ج.م'), findsOneWidget);
    });

    testWidgets('Error Localization', (WidgetTester tester) async {
      await tester.pumpWidget(
        TestApp(
          locale: const Locale('en'),
          child: Builder(
            builder: (context) {
              return Text(context.l10n.errorMessage('Database timeout'));
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Error: Database timeout'), findsOneWidget);
    });

    testWidgets('Validation Localization', (WidgetTester tester) async {
      await tester.pumpWidget(
        TestApp(
          locale: const Locale('en'),
          child: Builder(
            builder: (context) {
              return Text(context.l10n.invalidNumber);
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Please enter a valid positive number'), findsOneWidget);
    });
  });
}
