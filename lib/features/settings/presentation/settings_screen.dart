import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warshaty/features/settings/presentation/widgets/delete_data_dialog.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:warshaty/core/di/injection_container.dart';
import 'package:warshaty/core/l10n/l10n_extension.dart';
import 'package:warshaty/core/services/backup_service.dart';
import 'package:warshaty/core/services/datetime_service.dart';
import 'package:warshaty/core/services/storage_service.dart';
import 'package:warshaty/core/utils/responsive.dart';
import 'package:warshaty/core/widgets/app_button.dart';
import 'package:warshaty/core/widgets/app_card.dart';
import 'package:warshaty/core/widgets/app_text_field.dart';
import 'package:warshaty/core/widgets/snackbar_helper.dart';
import 'package:warshaty/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:warshaty/features/settings/presentation/cubit/settings_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _workshopNameController = TextEditingController();
  final _workshopPhoneController = TextEditingController();
  final _workshopAddressController = TextEditingController();
  late final StorageService storage;

  @override
  void initState() {
    super.initState();
    storage = sl<StorageService>();
    _workshopNameController.text = storage.workshopName;
    _workshopPhoneController.text = storage.workshopPhone;
    _workshopAddressController.text = storage.workshopAddress;
  }

  @override
  void dispose() {
    _workshopNameController.dispose();
    _workshopPhoneController.dispose();
    _workshopAddressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTablet = Responsive.isTablet(context);
    final padding = Responsive.pagePadding(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: SafeArea(
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) {
            return SingleChildScrollView(
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Workshop Information Group
                  Text(
                    l10n.workshopInfo,
                    style: TextStyle(
                      fontSize: isTablet ? 20.sp : 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12.h),

                  AppCard(
                    child: Column(
                      children: [
                        AppTextField(
                          label: l10n.workshopName,
                          controller: _workshopNameController,
                          prefixIcon: Icons.storefront_outlined,
                        ),
                        AppTextField(
                          label: l10n.workshopPhone,
                          controller: _workshopPhoneController,
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_outlined,
                        ),
                        AppTextField(
                          label: l10n.workshopAddress,
                          controller: _workshopAddressController,
                          prefixIcon: Icons.location_on_outlined,
                        ),
                        SizedBox(height: 8.h),
                        SizedBox(
                          width: double.infinity,
                          child: AppButton(
                            text: l10n.save,
                            onPressed: () async {
                              await storage.setWorkshopInfo(
                                _workshopNameController.text.trim(),
                                _workshopPhoneController.text.trim(),
                                _workshopAddressController.text.trim(),
                              );
                              if (context.mounted) {
                                SnackbarHelper.showSuccess(
                                  context,
                                  l10n.success,
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 24.h),

                  // Application Preferences Group
                  Text(
                    l10n.appPreferences,
                    style: TextStyle(
                      fontSize: isTablet ? 20.sp : 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12.h),

                  AppCard(
                    child: Column(
                      children: [
                        // Language Switcher
                        ListTile(
                          leading: Icon(Icons.language_outlined, size: 22.sp),
                          title: Text(
                            l10n.language,
                            style: TextStyle(fontSize: 15.sp),
                          ),
                          trailing: DropdownButton<String>(
                            value: state.locale.languageCode,
                            underline: const SizedBox(),
                            items: [
                              DropdownMenuItem(
                                value: 'ar',
                                child: Text(
                                  l10n.arabic,
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'en',
                                child: Text(
                                  l10n.english,
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                context.read<SettingsCubit>().updateLocale(
                                  Locale(val),
                                );
                              }
                            },
                          ),
                        ),
                        Divider(height: 1.r),
                        // Theme Switcher
                        ListTile(
                          leading: Icon(Icons.palette_outlined, size: 22.sp),
                          title: Text(
                            l10n.theme,
                            style: TextStyle(fontSize: 15.sp),
                          ),
                          trailing: DropdownButton<String>(
                            value: state.themeMode == ThemeMode.light
                                ? 'light'
                                : state.themeMode == ThemeMode.dark
                                ? 'dark'
                                : 'system',
                            underline: const SizedBox(),
                            items: [
                              DropdownMenuItem(
                                value: 'system',
                                child: Text(
                                  l10n.themeSystem,
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'light',
                                child: Text(
                                  l10n.themeLight,
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'dark',
                                child: Text(
                                  l10n.themeDark,
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                final mode = val == 'light'
                                    ? ThemeMode.light
                                    : val == 'dark'
                                    ? ThemeMode.dark
                                    : ThemeMode.system;
                                context.read<SettingsCubit>().updateThemeMode(
                                  mode,
                                );
                              }
                            },
                          ),
                        ),
                        Divider(height: 1.r),
                        // Timezone Selector
                        ListTile(
                          leading: Icon(Icons.public_outlined, size: 22.sp),
                          title: Text(
                            l10n.timezone,
                            style: TextStyle(fontSize: 15.sp),
                          ),
                          subtitle: Text(
                            l10n.timezoneDescription,
                            style: TextStyle(fontSize: 12.sp),
                          ),
                          trailing: SizedBox(
                            width: 150,
                            child: DropdownButton<String>(
                              value:
                                  supportedTimeZones.any(
                                    (t) => t.id == state.timeZone,
                                  )
                                  ? state.timeZone
                                  : supportedTimeZones.first.id,
                              underline: const SizedBox(),
                              isExpanded: true,
                              items: supportedTimeZones.map((tz) {
                                return DropdownMenuItem<String>(
                                  value: tz.id,
                                  child: Text(
                                    tz.displayName,
                                    style: TextStyle(fontSize: 14.sp),
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  context.read<SettingsCubit>().updateTimeZone(
                                    val,
                                  );
                                }
                              },
                            ),
                          ),
                        ),
                        Divider(height: 1.r),
                        // Daylight Saving Time (DST) Toggle
                        SwitchListTile(
                          activeThumbColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          secondary: Icon(Icons.wb_sunny_outlined, size: 22.sp),
                          title: Text(
                            l10n.daylightSaving,
                            style: TextStyle(fontSize: 15.sp),
                          ),
                          subtitle: Text(
                            l10n.dstDescription,
                            style: TextStyle(fontSize: 12.sp),
                          ),
                          value: state.isDstEnabled,
                          onChanged: (val) {
                            context.read<SettingsCubit>().updateDstEnabled(
                              isEnabled: val,
                            );
                          },
                        ),
                        Divider(height: 1.r),
                      ],
                    ),
                  ),

                  SizedBox(height: 24.h),

                  // Notifications Group
                  Text(
                    l10n.notificationsSettings,
                    style: TextStyle(
                      fontSize: isTablet ? 20.sp : 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  AppCard(
                    child: Column(
                      children: [
                        SwitchListTile(
                          activeThumbColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          secondary: Icon(
                            Icons.money_off_outlined,
                            size: 22.sp,
                          ),
                          title: Text(
                            l10n.debtNotifications,
                            style: TextStyle(fontSize: 15.sp),
                          ),
                          subtitle: Text(
                            l10n.debtNotificationsDesc,
                            style: TextStyle(fontSize: 12.sp),
                          ),
                          value: state.debtDueNotificationsEnabled,
                          onChanged: (val) {
                            context
                                .read<SettingsCubit>()
                                .updateDebtDueNotifications(val);
                          },
                        ),
                        Divider(height: 1.r),
                        SwitchListTile(
                          activeThumbColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          secondary: Icon(
                            Icons.inventory_2_outlined,
                            size: 22.sp,
                          ),
                          title: Text(
                            l10n.inventoryNotifications,
                            style: TextStyle(fontSize: 15.sp),
                          ),
                          subtitle: Text(
                            l10n.inventoryNotificationsDesc,
                            style: TextStyle(fontSize: 12.sp),
                          ),
                          value: state.lowStockNotificationsEnabled,
                          onChanged: (val) {
                            context
                                .read<SettingsCubit>()
                                .updateLowStockNotifications(val);
                          },
                        ),
                        Divider(height: 1.r),
                        SwitchListTile(
                          activeThumbColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          secondary: Icon(
                            Icons.build_circle_outlined,
                            size: 22.sp,
                          ),
                          title: Text(
                            l10n.repairNotifications,
                            style: TextStyle(fontSize: 15.sp),
                          ),
                          subtitle: Text(
                            l10n.repairNotificationsDesc,
                            style: TextStyle(fontSize: 12.sp),
                          ),
                          value: state.repairStatusNotificationsEnabled,
                          onChanged: (val) {
                            context
                                .read<SettingsCubit>()
                                .updateRepairStatusNotifications(val);
                          },
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 24.h),

                  // Backup & Restore Section
                  Text(
                    l10n.backupRestore,
                    style: TextStyle(
                      fontSize: isTablet ? 20.sp : 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12.h),

                  AppCard(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            Icons.upload_file_outlined,
                            color: Theme.of(context).colorScheme.primary,
                            size: 22.sp,
                          ),
                          title: Text(
                            l10n.exportBackup,
                            style: TextStyle(fontSize: 15.sp),
                          ),
                          subtitle: Text(
                            l10n.saveJsonBackup,
                            style: TextStyle(fontSize: 12.sp),
                          ),
                          onTap: () async {
                            final backup = sl<BackupService>();
                            final path = await backup.exportBackup();
                            if (path != null && context.mounted) {
                              SnackbarHelper.showSuccess(
                                context,
                                '${l10n.backupSuccess}: $path',
                              );
                            }
                          },
                        ),
                        Divider(height: 1.r),
                        ListTile(
                          leading: Icon(
                            Icons.download_for_offline_outlined,
                            color: Theme.of(context).colorScheme.tertiary,
                            size: 22.sp,
                          ),
                          title: Text(
                            l10n.importBackup,
                            style: TextStyle(fontSize: 15.sp),
                          ),
                          subtitle: Text(
                            l10n.restoreFromJson,
                            style: TextStyle(fontSize: 12.sp),
                          ),
                          onTap: () async {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text(
                                  l10n.restoreData,
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                content: Text(
                                  l10n.restoreWarning,
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: Text(
                                      l10n.cancel,
                                      style: TextStyle(fontSize: 14.sp),
                                    ),
                                  ),
                                  AppButton(
                                    text: l10n.confirm,
                                    onPressed: () async {
                                      Navigator.pop(ctx);
                                      final backup = sl<BackupService>();
                                      final success = await backup
                                          .importBackup();
                                      if (success && context.mounted) {
                                        SnackbarHelper.showSuccess(
                                          context,
                                          l10n.restoreSuccess,
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 28.h),

                  // Data Management Group (Danger Zone)
                  Text(
                    l10n.dataManagement,
                    style: TextStyle(
                      fontSize: isTablet ? 20.sp : 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  SizedBox(height: 12.h),

                  AppCard(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.red,
                            size: 22.sp,
                          ),
                          title: Text(
                            l10n.dangerZone,
                            style: TextStyle(
                              fontSize: 15.sp,
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            l10n.deleteAllWorkshopData,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.red,
                            ),
                          ),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => const DeleteDataDialog(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Samsung One UI About Section Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.2),
                        width: 1.r,
                      ),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 32.r,
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          child: Image.asset(
                            'assets/logo/logo.png',
                            width: 40.w,
                            height: 40.h,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          l10n.appName,
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          l10n.appVersion,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          l10n.aboutDescription,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13.sp, height: 1.4),
                        ),
                        Divider(height: 24.h),
                        Text(
                          l10n.developerInfo,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Theme.of(context).disabledColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          l10n.copyright,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: Theme.of(context).disabledColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 28.h),

                  // Developer Contact Section
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primaryContainer.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: Theme.of(
                          context,
                        ).colorScheme.primaryContainer.withValues(alpha: 0.3),
                        width: 1.r,
                      ),
                    ),
                    child: GestureDetector(
                      onTap: () async {
                        try {
                          final telegramUrl = Uri.parse(
                            'tg://user?id=ahmedsaid_3',
                          );
                          if (await canLaunchUrl(telegramUrl)) {
                            await launchUrl(telegramUrl);
                          } else {
                            final webUrl = Uri.parse(
                              'https://t.me/ahmedsaid_3',
                            );
                            await launchUrl(
                              webUrl,
                              mode: LaunchMode.externalApplication,
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            SnackbarHelper.showError(
                              context,
                              l10n.telegramError,
                            );
                          }
                        }
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.message_outlined,
                            size: 24.sp,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              l10n.contactDeveloper,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 18.sp,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 32.h),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
