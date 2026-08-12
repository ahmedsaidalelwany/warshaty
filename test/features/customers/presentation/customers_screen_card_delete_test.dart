import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/customers/presentation/cubit/customers_cubit.dart';
import 'package:warshaty/features/customers/presentation/cubit/customers_state.dart';
import 'package:warshaty/features/customers/presentation/customers_screen.dart';
import 'package:warshaty/l10n/app_localizations.dart';

class FakeCustomersCubit extends Cubit<CustomersState>
    implements CustomersCubit {
  FakeCustomersCubit(super.initialState);

  int? deletedCustomerId;

  @override
  Future<void> delete(int id) async {
    deletedCustomerId = id;
    emit(const CustomerOperationSuccess('Customer deleted successfully'));
  }

  @override
  void loadCustomers() {}

  @override
  Future<void> search(String query) async {}

  @override
  Future<void> add(CustomerParams params) async {}

  @override
  Future<void> update(int id, CustomerParams params) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final testCustomer = CustomerEntity(
    id: 101,
    name: 'Ahmed Hassan',
    phone: '01012345678',
    createdAt: DateTime(2026, 1, 1),
  );

  Widget buildTestableWidget(
    Widget body,
    FakeCustomersCubit cubit, {
    Locale locale = const Locale('en'),
  }) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: BlocProvider<CustomersCubit>.value(value: cubit, child: body),
          ),
        ),
        GoRoute(
          path: '/customers/details/:id',
          builder: (context, state) =>
              const Scaffold(body: Text('Customer Details Screen')),
        ),
      ],
    );

    return ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (context, child) => MaterialApp.router(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }

  testWidgets(
    'Customer Card shows delete icon, opens confirmation dialog, cancel closes dialog',
    (tester) async {
      tester.view.physicalSize = const Size(360, 690);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final cubit = FakeCustomersCubit(CustomersLoaded([testCustomer]));

      await tester.pumpWidget(
        buildTestableWidget(const CustomersScreen(), cubit),
      );
      await tester.pumpAndSettle();

      // 1. Verify customer card and delete icon exist
      expect(find.text('Ahmed Hassan'), findsOneWidget);
      final deleteIconFinder = find.byKey(
        const Key('delete_customer_icon_101'),
      );
      expect(deleteIconFinder, findsOneWidget);

      // 2. Tap delete icon
      await tester.tap(deleteIconFinder, warnIfMissed: false);
      await tester.pumpAndSettle();

      // 3. Verify confirmation dialog appears with warnings
      expect(find.text('Delete Customer?'), findsOneWidget);
      expect(find.textContaining('Ahmed Hassan'), findsWidgets);
      expect(
        find.textContaining(
          "This will permanently delete the customer's repairs, payments, scheduled payments, and related data.",
        ),
        findsOneWidget,
      );
      expect(find.text('Cancel'), findsOneWidget);
      expect(
        find.byKey(const Key('confirm_delete_customer_button')),
        findsOneWidget,
      );

      // 4. Tap Cancel
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Dialog dismissed and delete was NOT called
      expect(find.text('Delete Customer?'), findsNothing);
      expect(cubit.deletedCustomerId, isNull);
    },
  );

  testWidgets('Tapping confirm delete on Customer Card triggers Cubit delete', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 690);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final cubit = FakeCustomersCubit(CustomersLoaded([testCustomer]));

    await tester.pumpWidget(
      buildTestableWidget(const CustomersScreen(), cubit),
    );
    await tester.pumpAndSettle();

    // 1. Tap delete icon on card
    await tester.tap(
      find.byKey(const Key('delete_customer_icon_101')),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();

    // 2. Tap Confirm Delete button
    await tester.tap(find.byKey(const Key('confirm_delete_customer_button')));
    await tester.pumpAndSettle();

    // 3. Verify cubit.delete(101) was called
    expect(cubit.deletedCustomerId, 101);
  });

  testWidgets(
    'Arabic / RTL layout opens delete confirmation dialog with Arabic strings',
    (tester) async {
      tester.view.physicalSize = const Size(360, 690);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final cubit = FakeCustomersCubit(CustomersLoaded([testCustomer]));

      await tester.pumpWidget(
        buildTestableWidget(
          const CustomersScreen(),
          cubit,
          locale: const Locale('ar'),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Tap delete icon on card in Arabic locale
      await tester.tap(
        find.byKey(const Key('delete_customer_icon_101')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      // 2. Verify Arabic title and warning content exist
      expect(find.text('حذف العميل؟'), findsOneWidget);
      expect(find.textContaining('Ahmed Hassan'), findsWidgets);
      expect(
        find.textContaining(
          'سيؤدي هذا إلى حذف جميع أوامر الصيانة والدفعات والدفعات المجدولة والبيانات المتعلقة بهذا العميل نهائياً.',
        ),
        findsOneWidget,
      );
      expect(find.text('إلغاء'), findsOneWidget);
    },
  );
}
