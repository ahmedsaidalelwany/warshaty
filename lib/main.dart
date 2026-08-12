import 'package:home_widget/home_widget.dart';
import 'package:warshaty/app/route_paths.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:warshaty/app/router.dart';
import 'package:warshaty/core/constants/app_constants.dart';
import 'package:warshaty/core/di/injection_container.dart' as di;
import 'package:warshaty/core/di/injection_container.dart';
import 'package:warshaty/core/services/notification_service.dart';
import 'package:warshaty/core/services/storage_service.dart';
import 'package:warshaty/core/services/widget_sync_service.dart';
import 'package:warshaty/core/theme/app_theme.dart';
import 'package:warshaty/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:warshaty/features/settings/presentation/cubit/settings_state.dart';
import 'package:warshaty/l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  await sl<NotificationService>().init(sl<StorageService>().timeZone);

  // Initialize Home Screen Widget snapshot on startup
  final currentLocale = sl<StorageService>().locale;
  await sl<WidgetSyncService>().syncWidget(locale: currentLocale);

  runApp(
    BlocProvider(
      create: (context) => sl<SettingsCubit>(),
      child: const WarshatyApp(),
    ),
  );
}

class WarshatyApp extends StatefulWidget {
  const WarshatyApp({super.key});

  @override
  State<WarshatyApp> createState() => _WarshatyAppState();
}

class _WarshatyAppState extends State<WarshatyApp> {
  @override
  void initState() {
    super.initState();
    _initWidgetDeepLinks();
  }

  void _initWidgetDeepLinks() {
    HomeWidget.initiallyLaunchedFromHomeWidget().then((uri) {
      if (uri != null) {
        _handleDeepLink(uri);
      }
    });

    HomeWidget.widgetClicked.listen((uri) {
      if (uri != null) {
        _handleDeepLink(uri);
      }
    });
  }

  void _handleDeepLink(Uri uri) {
    final host = uri.host;
    final path = uri.path.isNotEmpty
        ? uri.path
        : (host.isNotEmpty ? '/$host' : '/');

    if (path == '/debts' || host == 'debts') {
      appRouter.go(RoutePaths.debts);
    } else if (path == '/analytics' || host == 'analytics') {
      appRouter.go(RoutePaths.analytics);
    } else if (path == '/repairs' || host == 'repairs') {
      appRouter.go(RoutePaths.repairs);
    } else if (path == '/inventory' || host == 'inventory') {
      appRouter.go(RoutePaths.inventory);
    } else if (path == '/customers' || host == 'customers') {
      appRouter.go(RoutePaths.customers);
    } else if (path == '/' || path == '/dashboard' || host == 'dashboard') {
      appRouter.go(RoutePaths.dashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(
        AppConstants.designWidth,
        AppConstants.designHeight,
      ),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) {
            // Also sync widget when locale changes
            sl<WidgetSyncService>().syncWidget(
              locale: state.locale.languageCode,
            );

            return MaterialApp.router(
              onGenerateTitle: (context) => context.l10n.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: state.themeMode,
              locale: state.locale,
              supportedLocales: const [Locale('ar'), Locale('en')],
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              routerConfig: appRouter,
            );
          },
        );
      },
    );
  }
}
