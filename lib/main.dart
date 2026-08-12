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
import 'package:warshaty/core/theme/app_theme.dart';
import 'package:warshaty/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:warshaty/features/settings/presentation/cubit/settings_state.dart';
import 'package:warshaty/l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  await sl<NotificationService>().init(sl<StorageService>().timeZone);

  runApp(
    BlocProvider(
      create: (context) => sl<SettingsCubit>(),
      child: const WarshatyApp(),
    ),
  );
}

class WarshatyApp extends StatelessWidget {
  const WarshatyApp({super.key});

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
