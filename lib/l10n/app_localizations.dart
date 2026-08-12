import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Warshaty'**
  String get appName;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Motorcycle Workshop Management'**
  String get appSubtitle;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @repairs.
  ///
  /// In en, this message translates to:
  /// **'Work Orders'**
  String get repairs;

  /// No description provided for @workOrders.
  ///
  /// In en, this message translates to:
  /// **'Work Orders'**
  String get workOrders;

  /// No description provided for @newWorkOrder.
  ///
  /// In en, this message translates to:
  /// **'New Work Order'**
  String get newWorkOrder;

  /// No description provided for @workOrderTab.
  ///
  /// In en, this message translates to:
  /// **'Work Order'**
  String get workOrderTab;

  /// No description provided for @customerTab.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerTab;

  /// No description provided for @addCustomerQuick.
  ///
  /// In en, this message translates to:
  /// **'Add Customer (+)'**
  String get addCustomerQuick;

  /// No description provided for @inventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventory;

  /// No description provided for @debts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get debts;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get search;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currency;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Operation completed successfully'**
  String get success;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get error;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this record?'**
  String get deleteConfirm;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @settled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settled;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning ☀️'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon 🌤️'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening 🌙'**
  String get greetingEvening;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back 👋'**
  String get welcomeBack;

  /// No description provided for @activeRepairs.
  ///
  /// In en, this message translates to:
  /// **'Active Repairs'**
  String get activeRepairs;

  /// No description provided for @todaysRevenue.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Revenue'**
  String get todaysRevenue;

  /// No description provided for @todayRevenue.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Revenue'**
  String get todayRevenue;

  /// No description provided for @totalUnpaidDebt.
  ///
  /// In en, this message translates to:
  /// **'Total Unpaid Debt'**
  String get totalUnpaidDebt;

  /// No description provided for @lowStockAlerts.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Alerts'**
  String get lowStockAlerts;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @newRepair.
  ///
  /// In en, this message translates to:
  /// **'New Repair'**
  String get newRepair;

  /// No description provided for @newCustomer.
  ///
  /// In en, this message translates to:
  /// **'New Customer'**
  String get newCustomer;

  /// No description provided for @addInventory.
  ///
  /// In en, this message translates to:
  /// **'Add Spare Part'**
  String get addInventory;

  /// No description provided for @recentRepairs.
  ///
  /// In en, this message translates to:
  /// **'Recent Repairs'**
  String get recentRepairs;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @noActiveRepairs.
  ///
  /// In en, this message translates to:
  /// **'No active repairs at the moment'**
  String get noActiveRepairs;

  /// No description provided for @noLowStockAlerts.
  ///
  /// In en, this message translates to:
  /// **'All inventory items are sufficiently stocked 🎉'**
  String get noLowStockAlerts;

  /// No description provided for @customerList.
  ///
  /// In en, this message translates to:
  /// **'Customer Directory'**
  String get customerList;

  /// No description provided for @addCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add Customer'**
  String get addCustomer;

  /// No description provided for @addCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Customer'**
  String get addCustomerTitle;

  /// No description provided for @editCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit Customer'**
  String get editCustomer;

  /// No description provided for @editCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Customer'**
  String get editCustomerTitle;

  /// No description provided for @searchCustomer.
  ///
  /// In en, this message translates to:
  /// **'Search customers...'**
  String get searchCustomer;

  /// No description provided for @noCustomers.
  ///
  /// In en, this message translates to:
  /// **'No customers found'**
  String get noCustomers;

  /// No description provided for @customerDetails.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get customerDetails;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer Name'**
  String get customerName;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @debtBalance.
  ///
  /// In en, this message translates to:
  /// **'Debt Balance'**
  String get debtBalance;

  /// No description provided for @totalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total Paid'**
  String get totalPaid;

  /// No description provided for @repairHistory.
  ///
  /// In en, this message translates to:
  /// **'Repair History'**
  String get repairHistory;

  /// No description provided for @paymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment History'**
  String get paymentHistory;

  /// No description provided for @noCustomersFound.
  ///
  /// In en, this message translates to:
  /// **'No customers found'**
  String get noCustomersFound;

  /// No description provided for @noRecentRepairs.
  ///
  /// In en, this message translates to:
  /// **'No repair history for this customer'**
  String get noRecentRepairs;

  /// No description provided for @customerNotFound.
  ///
  /// In en, this message translates to:
  /// **'Customer profile not found'**
  String get customerNotFound;

  /// No description provided for @customerInitial.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get customerInitial;

  /// No description provided for @deleteCustomer.
  ///
  /// In en, this message translates to:
  /// **'Delete Customer'**
  String get deleteCustomer;

  /// No description provided for @deleteCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Customer?'**
  String get deleteCustomerTitle;

  /// No description provided for @deleteCustomerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {customerName}?'**
  String deleteCustomerConfirm(String customerName);

  /// No description provided for @deleteCustomerWarning.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete the customer\'s repairs, payments, scheduled payments, and related data.'**
  String get deleteCustomerWarning;

  /// No description provided for @customerDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Customer deleted successfully'**
  String get customerDeletedSuccess;

  /// No description provided for @customerDeletedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete customer'**
  String get customerDeletedError;

  /// No description provided for @repairDetails.
  ///
  /// In en, this message translates to:
  /// **'Repair Order Details'**
  String get repairDetails;

  /// No description provided for @createNewRepair.
  ///
  /// In en, this message translates to:
  /// **'Create Repair Order'**
  String get createNewRepair;

  /// No description provided for @createRepairTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Repair Order'**
  String get createRepairTitle;

  /// No description provided for @repairList.
  ///
  /// In en, this message translates to:
  /// **'Repair Orders List'**
  String get repairList;

  /// No description provided for @searchRepair.
  ///
  /// In en, this message translates to:
  /// **'Search repairs...'**
  String get searchRepair;

  /// No description provided for @bikeModel.
  ///
  /// In en, this message translates to:
  /// **'Motorcycle Model'**
  String get bikeModel;

  /// No description provided for @bikePlate.
  ///
  /// In en, this message translates to:
  /// **'Plate Number'**
  String get bikePlate;

  /// No description provided for @problemDescription.
  ///
  /// In en, this message translates to:
  /// **'Problem Description'**
  String get problemDescription;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Repair Status'**
  String get status;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statusInProgress;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get statusDelivered;

  /// No description provided for @partsCost.
  ///
  /// In en, this message translates to:
  /// **'Parts Total'**
  String get partsCost;

  /// No description provided for @laborCost.
  ///
  /// In en, this message translates to:
  /// **'Labor / Service Fee'**
  String get laborCost;

  /// No description provided for @totalCost.
  ///
  /// In en, this message translates to:
  /// **'Grand Total'**
  String get totalCost;

  /// No description provided for @paidAmount.
  ///
  /// In en, this message translates to:
  /// **'Paid Amount'**
  String get paidAmount;

  /// No description provided for @remainingAmount.
  ///
  /// In en, this message translates to:
  /// **'Remaining Debt'**
  String get remainingAmount;

  /// No description provided for @selectCustomer.
  ///
  /// In en, this message translates to:
  /// **'Select Customer'**
  String get selectCustomer;

  /// No description provided for @addPart.
  ///
  /// In en, this message translates to:
  /// **'Add Part to Order'**
  String get addPart;

  /// No description provided for @addPartToRepair.
  ///
  /// In en, this message translates to:
  /// **'Add Part to Order'**
  String get addPartToRepair;

  /// No description provided for @selectPart.
  ///
  /// In en, this message translates to:
  /// **'Select Spare Part'**
  String get selectPart;

  /// No description provided for @usedParts.
  ///
  /// In en, this message translates to:
  /// **'Parts Used'**
  String get usedParts;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit Price'**
  String get unitPrice;

  /// No description provided for @repairNotFound.
  ///
  /// In en, this message translates to:
  /// **'Repair order not found'**
  String get repairNotFound;

  /// No description provided for @noPartsRecorded.
  ///
  /// In en, this message translates to:
  /// **'No spare parts recorded for this order'**
  String get noPartsRecorded;

  /// No description provided for @partName.
  ///
  /// In en, this message translates to:
  /// **'Part Name'**
  String get partName;

  /// No description provided for @partCode.
  ///
  /// In en, this message translates to:
  /// **'SKU / Part Code'**
  String get partCode;

  /// No description provided for @partNumber.
  ///
  /// In en, this message translates to:
  /// **'SKU / Part Code'**
  String get partNumber;

  /// No description provided for @stockQuantity.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get stockQuantity;

  /// No description provided for @currentStock.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get currentStock;

  /// No description provided for @minStockAlert.
  ///
  /// In en, this message translates to:
  /// **'Min Quantity Alert'**
  String get minStockAlert;

  /// No description provided for @minQuantity.
  ///
  /// In en, this message translates to:
  /// **'Min Quantity Alert'**
  String get minQuantity;

  /// No description provided for @buyPrice.
  ///
  /// In en, this message translates to:
  /// **'Purchase Price'**
  String get buyPrice;

  /// No description provided for @purchasePrice.
  ///
  /// In en, this message translates to:
  /// **'Purchase Price'**
  String get purchasePrice;

  /// No description provided for @sellPrice.
  ///
  /// In en, this message translates to:
  /// **'Selling Price'**
  String get sellPrice;

  /// No description provided for @sellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Selling Price'**
  String get sellingPrice;

  /// No description provided for @addPartTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Spare Part'**
  String get addPartTitle;

  /// No description provided for @editPartTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Spare Part'**
  String get editPartTitle;

  /// No description provided for @adjustStock.
  ///
  /// In en, this message translates to:
  /// **'Adjust Stock Level'**
  String get adjustStock;

  /// No description provided for @lowStockWarning.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Warning'**
  String get lowStockWarning;

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'Available Quantity'**
  String get inStock;

  /// No description provided for @noPartsFound.
  ///
  /// In en, this message translates to:
  /// **'No spare parts found in inventory'**
  String get noPartsFound;

  /// No description provided for @noInventory.
  ///
  /// In en, this message translates to:
  /// **'No spare parts found in inventory'**
  String get noInventory;

  /// No description provided for @searchInventory.
  ///
  /// In en, this message translates to:
  /// **'Search inventory...'**
  String get searchInventory;

  /// No description provided for @customerDebts.
  ///
  /// In en, this message translates to:
  /// **'Customer Debts Summary'**
  String get customerDebts;

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record Payment'**
  String get recordPayment;

  /// No description provided for @paymentAmount.
  ///
  /// In en, this message translates to:
  /// **'Payment Amount'**
  String get paymentAmount;

  /// No description provided for @paymentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded successfully'**
  String get paymentSuccess;

  /// No description provided for @pendingPayments.
  ///
  /// In en, this message translates to:
  /// **'Pending Payments'**
  String get pendingPayments;

  /// No description provided for @paidDebts.
  ///
  /// In en, this message translates to:
  /// **'Paid & Settled Accounts'**
  String get paidDebts;

  /// No description provided for @paymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment Type'**
  String get paymentStatus;

  /// No description provided for @paidInFull.
  ///
  /// In en, this message translates to:
  /// **'Paid in Full (Settlement)'**
  String get paidInFull;

  /// No description provided for @partialPayment.
  ///
  /// In en, this message translates to:
  /// **'Partial Payment'**
  String get partialPayment;

  /// No description provided for @noPendingDebts.
  ///
  /// In en, this message translates to:
  /// **'No pending debts 🎉'**
  String get noPendingDebts;

  /// No description provided for @noSettledAccounts.
  ///
  /// In en, this message translates to:
  /// **'No settled accounts yet'**
  String get noSettledAccounts;

  /// No description provided for @noPaymentHistory.
  ///
  /// In en, this message translates to:
  /// **'No payment history logged yet'**
  String get noPaymentHistory;

  /// No description provided for @noPaymentsRecorded.
  ///
  /// In en, this message translates to:
  /// **'No payments recorded for this profile'**
  String get noPaymentsRecorded;

  /// No description provided for @fullSettlement.
  ///
  /// In en, this message translates to:
  /// **'Full Settlement'**
  String get fullSettlement;

  /// No description provided for @partialPaymentNote.
  ///
  /// In en, this message translates to:
  /// **'Partial payment'**
  String get partialPaymentNote;

  /// No description provided for @paymentReceived.
  ///
  /// In en, this message translates to:
  /// **'Payment received'**
  String get paymentReceived;

  /// No description provided for @workshopInfo.
  ///
  /// In en, this message translates to:
  /// **'Workshop Information'**
  String get workshopInfo;

  /// No description provided for @workshopName.
  ///
  /// In en, this message translates to:
  /// **'Workshop Name'**
  String get workshopName;

  /// No description provided for @workshopPhone.
  ///
  /// In en, this message translates to:
  /// **'Workshop Contact Phone'**
  String get workshopPhone;

  /// No description provided for @workshopAddress.
  ///
  /// In en, this message translates to:
  /// **'Workshop Address'**
  String get workshopAddress;

  /// No description provided for @appPreferences.
  ///
  /// In en, this message translates to:
  /// **'Application Preferences'**
  String get appPreferences;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme Mode'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get themeDark;

  /// No description provided for @daylightSaving.
  ///
  /// In en, this message translates to:
  /// **'Daylight Saving Time (DST)'**
  String get daylightSaving;

  /// No description provided for @dstDescription.
  ///
  /// In en, this message translates to:
  /// **'Advance clock by +1 hour (+1)'**
  String get dstDescription;

  /// No description provided for @timezone.
  ///
  /// In en, this message translates to:
  /// **''**
  String get timezone;

  /// No description provided for @timezoneDescription.
  ///
  /// In en, this message translates to:
  /// **''**
  String get timezoneDescription;

  /// No description provided for @currentTime.
  ///
  /// In en, this message translates to:
  /// **'Current Time'**
  String get currentTime;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Data Management'**
  String get backupRestore;

  /// No description provided for @backupData.
  ///
  /// In en, this message translates to:
  /// **'Export Backup File (JSON)'**
  String get backupData;

  /// No description provided for @restoreData.
  ///
  /// In en, this message translates to:
  /// **'Import & Restore Backup'**
  String get restoreData;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export Backup File (JSON)'**
  String get exportBackup;

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Import Backup File (JSON)'**
  String get importBackup;

  /// No description provided for @backupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup exported successfully'**
  String get backupSuccess;

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup imported successfully'**
  String get importSuccess;

  /// No description provided for @restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data restored successfully'**
  String get restoreSuccess;

  /// No description provided for @restoreWarning.
  ///
  /// In en, this message translates to:
  /// **'Restoring backup will replace current application data. Do you want to proceed?'**
  String get restoreWarning;

  /// No description provided for @contactDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Contact the developer - Click here'**
  String get contactDeveloper;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About Application'**
  String get about;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About Application'**
  String get aboutApp;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0 (Production Release)'**
  String get appVersion;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'Warshaty (ورشتي) is a high-performance, offline-first motorcycle workshop management software designed for real workshop owners and mechanics.'**
  String get aboutDescription;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'Offline Motorcycle Workshop Management System'**
  String get appDescription;

  /// No description provided for @developerInfo.
  ///
  /// In en, this message translates to:
  /// **'Developed by Ahmed Said Al-Alwani'**
  String get developerInfo;

  /// No description provided for @copyright.
  ///
  /// In en, this message translates to:
  /// **'© 2026 Warshaty. All rights reserved.'**
  String get copyright;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid positive number'**
  String get invalidNumber;

  /// No description provided for @insufficientStock.
  ///
  /// In en, this message translates to:
  /// **'Insufficient stock in inventory'**
  String get insufficientStock;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @analytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analytics;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @operationMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get operationMaintenance;

  /// No description provided for @operationSparePartSale.
  ///
  /// In en, this message translates to:
  /// **'Spare Part Sale'**
  String get operationSparePartSale;

  /// No description provided for @operationOilChange.
  ///
  /// In en, this message translates to:
  /// **'Oil Change'**
  String get operationOilChange;

  /// No description provided for @analyticsAndReports.
  ///
  /// In en, this message translates to:
  /// **'Analytics & Reports'**
  String get analyticsAndReports;

  /// No description provided for @noRevenueData.
  ///
  /// In en, this message translates to:
  /// **'No revenue data.'**
  String get noRevenueData;

  /// No description provided for @noInventoryData.
  ///
  /// In en, this message translates to:
  /// **'No inventory data.'**
  String get noInventoryData;

  /// No description provided for @soldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Sold: {quantity}'**
  String soldQuantity(String quantity);

  /// No description provided for @noCustomerData.
  ///
  /// In en, this message translates to:
  /// **'No customer data.'**
  String get noCustomerData;

  /// No description provided for @customerStats.
  ///
  /// In en, this message translates to:
  /// **'Repairs: {repairs} | Debt: {debt}'**
  String customerStats(String repairs, String debt);

  /// No description provided for @errorMessage.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String errorMessage(String message);

  /// No description provided for @scanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan Barcode'**
  String get scanBarcode;

  /// No description provided for @oilCost.
  ///
  /// In en, this message translates to:
  /// **'Oil Cost'**
  String get oilCost;

  /// No description provided for @oilType.
  ///
  /// In en, this message translates to:
  /// **'Oil Type'**
  String get oilType;

  /// No description provided for @selectedParts.
  ///
  /// In en, this message translates to:
  /// **'Selected Parts'**
  String get selectedParts;

  /// No description provided for @oilDetails.
  ///
  /// In en, this message translates to:
  /// **'Oil Details'**
  String get oilDetails;

  /// No description provided for @saveJsonBackup.
  ///
  /// In en, this message translates to:
  /// **'Save JSON database backup file'**
  String get saveJsonBackup;

  /// No description provided for @restoreFromJson.
  ///
  /// In en, this message translates to:
  /// **'Restore database from JSON file'**
  String get restoreFromJson;

  /// No description provided for @alignBarcode.
  ///
  /// In en, this message translates to:
  /// **'Align barcode within the frame'**
  String get alignBarcode;

  /// No description provided for @generateBarcode.
  ///
  /// In en, this message translates to:
  /// **'Generate Barcode'**
  String get generateBarcode;

  /// No description provided for @debt.
  ///
  /// In en, this message translates to:
  /// **'Debt'**
  String get debt;

  /// No description provided for @payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// No description provided for @addPayment.
  ///
  /// In en, this message translates to:
  /// **'Add Payment'**
  String get addPayment;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @revenueOverTime.
  ///
  /// In en, this message translates to:
  /// **'Revenue Over Time'**
  String get revenueOverTime;

  /// No description provided for @topPerformingInventory.
  ///
  /// In en, this message translates to:
  /// **'Top Performing Inventory'**
  String get topPerformingInventory;

  /// No description provided for @topCustomers.
  ///
  /// In en, this message translates to:
  /// **'Top Customers'**
  String get topCustomers;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @analyticsLoadError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while loading analytics'**
  String get analyticsLoadError;

  /// No description provided for @notificationsSettings.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsSettings;

  /// No description provided for @debtNotifications.
  ///
  /// In en, this message translates to:
  /// **'Debt Notifications'**
  String get debtNotifications;

  /// No description provided for @debtNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Alert when debts are due'**
  String get debtNotificationsDesc;

  /// No description provided for @inventoryNotifications.
  ///
  /// In en, this message translates to:
  /// **'Inventory Notifications'**
  String get inventoryNotifications;

  /// No description provided for @inventoryNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Alert when inventory is low'**
  String get inventoryNotificationsDesc;

  /// No description provided for @repairNotifications.
  ///
  /// In en, this message translates to:
  /// **'Repair Notifications'**
  String get repairNotifications;

  /// No description provided for @repairNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Alert when repairs are completed'**
  String get repairNotificationsDesc;

  /// No description provided for @telegramError.
  ///
  /// In en, this message translates to:
  /// **'Error opening Telegram'**
  String get telegramError;

  /// No description provided for @dataManagement.
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get dataManagement;

  /// No description provided for @dangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger Zone'**
  String get dangerZone;

  /// No description provided for @deleteAllWorkshopData.
  ///
  /// In en, this message translates to:
  /// **'Delete All Workshop Data'**
  String get deleteAllWorkshopData;

  /// No description provided for @deleteWorkshopDataWarning.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all workshop data? This action cannot be undone.'**
  String get deleteWorkshopDataWarning;

  /// No description provided for @deleteWorkshopDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'Type \'{word}\' to confirm'**
  String deleteWorkshopDataConfirm(Object word);

  /// No description provided for @deleteWord.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get deleteWord;

  /// No description provided for @deleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting...'**
  String get deleting;

  /// No description provided for @deleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'All workshop data has been successfully deleted.'**
  String get deleteSuccess;

  /// No description provided for @deleteFailure.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete workshop data.'**
  String get deleteFailure;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get confirmDelete;

  /// No description provided for @scheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get scheduled;

  /// No description provided for @noScheduledPayments.
  ///
  /// In en, this message translates to:
  /// **'No scheduled payments'**
  String get noScheduledPayments;

  /// No description provided for @paymentConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed'**
  String get paymentConfirmed;

  /// No description provided for @scheduledPaymentsWithCount.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Payments ({count})'**
  String scheduledPaymentsWithCount(int count);

  /// No description provided for @paymentReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Reminder'**
  String get paymentReminderTitle;

  /// No description provided for @paymentReminderBody.
  ///
  /// In en, this message translates to:
  /// **'A payment of {amount} is due tomorrow for {customerName}'**
  String paymentReminderBody(String amount, String customerName);

  /// No description provided for @paymentDueTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Due Today'**
  String get paymentDueTodayTitle;

  /// No description provided for @paymentDueTodayBody.
  ///
  /// In en, this message translates to:
  /// **'A payment of {amount} is due today for {customerName}'**
  String paymentDueTodayBody(String amount, String customerName);

  /// No description provided for @paymentOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Overdue'**
  String get paymentOverdueTitle;

  /// No description provided for @paymentOverdueBody.
  ///
  /// In en, this message translates to:
  /// **'A payment of {amount} is overdue for {customerName}'**
  String paymentOverdueBody(String amount, String customerName);

  /// No description provided for @lowStockAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Alert'**
  String get lowStockAlertTitle;

  /// No description provided for @lowStockAlertBody.
  ///
  /// In en, this message translates to:
  /// **'{itemName} is running low on stock ({quantity} remaining).'**
  String lowStockAlertBody(String itemName, String quantity);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
