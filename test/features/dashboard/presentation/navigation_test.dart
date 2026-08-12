import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/app/route_paths.dart';

void main() {
  group('Navigation Routes Regression', () {
    test('Customers route exists', () {
      expect(RoutePaths.customers, '/customers');
    });

    test('Notifications route exists', () {
      expect(RoutePaths.notifications, '/notifications');
    });

    test('More route exists', () {
      expect(RoutePaths.more, '/more');
    });

    test('Settings route exists', () {
      expect(RoutePaths.settings, '/settings');
    });
  });
}
