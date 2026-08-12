// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Warshaty';

  @override
  String get appSubtitle => 'Offline Motorcycle Workshop Management';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get customers => 'Customers';

  @override
  String get repairs => 'Work Orders';

  @override
  String get workOrders => 'Work Orders';

  @override
  String get newWorkOrder => 'New Work Order';

  @override
  String get workOrderTab => 'Work Order';

  @override
  String get customerTab => 'Customer';

  @override
  String get addCustomerQuick => 'Add Customer (+)';

  @override
  String get inventory => 'Inventory';

  @override
  String get debts => 'Debts';

  @override
  String get settings => 'Settings';

  @override
  String get search => 'Search...';

  @override
  String get all => 'All';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get confirm => 'Confirm';

  @override
  String get actions => 'Actions';

  @override
  String get notes => 'Notes';

  @override
  String get currency => 'EGP';

  @override
  String get success => 'Operation completed successfully';

  @override
  String get error => 'An error occurred';

  @override
  String get deleteConfirm => 'Are you sure you want to delete this record?';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get settled => 'Settled';

  @override
  String get arabic => 'Arabic';

  @override
  String get english => 'English';

  @override
  String get greetingMorning => 'Good Morning ☀️';

  @override
  String get greetingAfternoon => 'Good Afternoon 🌤️';

  @override
  String get greetingEvening => 'Good Evening 🌙';

  @override
  String get welcomeBack => 'Welcome Back 👋';

  @override
  String get activeRepairs => 'Active Repairs';

  @override
  String get todaysRevenue => 'Today\'s Revenue';

  @override
  String get todayRevenue => 'Today\'s Revenue';

  @override
  String get totalUnpaidDebt => 'Total Unpaid Debt';

  @override
  String get lowStockAlerts => 'Low Stock Alerts';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get newRepair => 'New Repair';

  @override
  String get newCustomer => 'New Customer';

  @override
  String get addInventory => 'Add Spare Part';

  @override
  String get recentRepairs => 'Recent Repairs';

  @override
  String get viewAll => 'View All';

  @override
  String get noActiveRepairs => 'No active repairs at the moment';

  @override
  String get noLowStockAlerts =>
      'All inventory items are sufficiently stocked 🎉';

  @override
  String get customerList => 'Customer Directory';

  @override
  String get addCustomer => 'Add Customer';

  @override
  String get addCustomerTitle => 'Add Customer';

  @override
  String get editCustomer => 'Edit Customer';

  @override
  String get editCustomerTitle => 'Edit Customer';

  @override
  String get searchCustomer => 'Search customers...';

  @override
  String get noCustomers => 'No customers found';

  @override
  String get customerDetails => 'Customer Details';

  @override
  String get customerName => 'Customer Name';

  @override
  String get phone => 'Phone Number';

  @override
  String get address => 'Address';

  @override
  String get debtBalance => 'Debt Balance';

  @override
  String get totalPaid => 'Total Paid';

  @override
  String get repairHistory => 'Repair History';

  @override
  String get paymentHistory => 'Payment History';

  @override
  String get noCustomersFound => 'No customers found';

  @override
  String get noRecentRepairs => 'No repair history for this customer';

  @override
  String get customerNotFound => 'Customer profile not found';

  @override
  String get customerInitial => 'C';

  @override
  String get deleteCustomer => 'Delete Customer';

  @override
  String get deleteCustomerTitle => 'Delete Customer?';

  @override
  String deleteCustomerConfirm(String customerName) {
    return 'Are you sure you want to delete $customerName?';
  }

  @override
  String get deleteCustomerWarning =>
      'This will permanently delete the customer\'s repairs, payments, scheduled payments, and related data.';

  @override
  String get customerDeletedSuccess => 'Customer deleted successfully';

  @override
  String get customerDeletedError => 'Failed to delete customer';

  @override
  String get repairDetails => 'Repair Order Details';

  @override
  String get createNewRepair => 'Create Repair Order';

  @override
  String get createRepairTitle => 'Create Repair Order';

  @override
  String get repairList => 'Repair Orders List';

  @override
  String get searchRepair => 'Search repairs...';

  @override
  String get bikeModel => 'Motorcycle Model';

  @override
  String get bikePlate => 'Plate Number';

  @override
  String get problemDescription => 'Problem Description';

  @override
  String get status => 'Repair Status';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusInProgress => 'In Progress';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get partsCost => 'Parts Total';

  @override
  String get laborCost => 'Labor / Service Fee';

  @override
  String get totalCost => 'Grand Total';

  @override
  String get paidAmount => 'Paid Amount';

  @override
  String get remainingAmount => 'Remaining Debt';

  @override
  String get selectCustomer => 'Select Customer';

  @override
  String get addPart => 'Add Part to Order';

  @override
  String get addPartToRepair => 'Add Part to Order';

  @override
  String get selectPart => 'Select Spare Part';

  @override
  String get usedParts => 'Parts Used';

  @override
  String get quantity => 'Quantity';

  @override
  String get unitPrice => 'Unit Price';

  @override
  String get repairNotFound => 'Repair order not found';

  @override
  String get noPartsRecorded => 'No spare parts recorded for this order';

  @override
  String get partName => 'Part Name';

  @override
  String get partCode => 'SKU / Part Code';

  @override
  String get partNumber => 'SKU / Part Code';

  @override
  String get stockQuantity => 'In Stock';

  @override
  String get currentStock => 'In Stock';

  @override
  String get minStockAlert => 'Min Quantity Alert';

  @override
  String get minQuantity => 'Min Quantity Alert';

  @override
  String get buyPrice => 'Purchase Price';

  @override
  String get purchasePrice => 'Purchase Price';

  @override
  String get sellPrice => 'Selling Price';

  @override
  String get sellingPrice => 'Selling Price';

  @override
  String get addPartTitle => 'Add New Spare Part';

  @override
  String get editPartTitle => 'Edit Spare Part';

  @override
  String get adjustStock => 'Adjust Stock Level';

  @override
  String get lowStockWarning => 'Low Stock Warning';

  @override
  String get inStock => 'Available Quantity';

  @override
  String get noPartsFound => 'No spare parts found in inventory';

  @override
  String get noInventory => 'No spare parts found in inventory';

  @override
  String get searchInventory => 'Search inventory...';

  @override
  String get customerDebts => 'Customer Debts Summary';

  @override
  String get recordPayment => 'Record Payment';

  @override
  String get paymentAmount => 'Payment Amount';

  @override
  String get paymentSuccess => 'Payment recorded successfully';

  @override
  String get pendingPayments => 'Pending Payments';

  @override
  String get paidDebts => 'Paid & Settled Accounts';

  @override
  String get paymentStatus => 'Payment Type';

  @override
  String get paidInFull => 'Paid in Full (Settlement)';

  @override
  String get partialPayment => 'Partial Payment';

  @override
  String get noPendingDebts => 'No pending debts 🎉';

  @override
  String get noSettledAccounts => 'No settled accounts yet';

  @override
  String get noPaymentHistory => 'No payment history logged yet';

  @override
  String get noPaymentsRecorded => 'No payments recorded for this profile';

  @override
  String get fullSettlement => 'Full Settlement';

  @override
  String get partialPaymentNote => 'Partial payment';

  @override
  String get paymentReceived => 'Payment received';

  @override
  String get workshopInfo => 'Workshop Information';

  @override
  String get workshopName => 'Workshop Name';

  @override
  String get workshopPhone => 'Workshop Contact Phone';

  @override
  String get workshopAddress => 'Workshop Address';

  @override
  String get appPreferences => 'Application Preferences';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme Mode';

  @override
  String get themeSystem => 'System Default';

  @override
  String get themeLight => 'Light Mode';

  @override
  String get themeDark => 'Dark Mode';

  @override
  String get daylightSaving => 'Daylight Saving Time (DST)';

  @override
  String get dstDescription => 'Advance clock by +1 hour (+1)';

  @override
  String get timezone => '';

  @override
  String get timezoneDescription => '';

  @override
  String get currentTime => 'Current Time';

  @override
  String get backupRestore => 'Backup & Data Management';

  @override
  String get backupData => 'Export Backup File (JSON)';

  @override
  String get restoreData => 'Import & Restore Backup';

  @override
  String get exportBackup => 'Export Backup File (JSON)';

  @override
  String get importBackup => 'Import Backup File (JSON)';

  @override
  String get backupSuccess => 'Backup exported successfully';

  @override
  String get importSuccess => 'Backup imported successfully';

  @override
  String get restoreSuccess => 'Data restored successfully';

  @override
  String get restoreWarning =>
      'Restoring backup will replace current application data. Do you want to proceed?';

  @override
  String get contactDeveloper => 'Contact the developer - Click here';

  @override
  String get about => 'About Application';

  @override
  String get aboutApp => 'About Application';

  @override
  String get appVersion => 'Version 1.0.0 (Production Release)';

  @override
  String get aboutDescription =>
      'Warshaty (ورشتي) is a high-performance, offline-first motorcycle workshop management software designed for real workshop owners and mechanics.';

  @override
  String get appDescription => 'Offline Motorcycle Workshop Management System';

  @override
  String get developerInfo => 'Developed by Ahmed Said Al-Alwani';

  @override
  String get copyright => '© 2026 Warshaty. All rights reserved.';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get requiredField => 'This field is required';

  @override
  String get invalidNumber => 'Please enter a valid positive number';

  @override
  String get insufficientStock => 'Insufficient stock in inventory';

  @override
  String get more => 'More';

  @override
  String get notifications => 'Notifications';

  @override
  String get analytics => 'Analytics';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get clearAll => 'Clear All';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get operationMaintenance => 'Maintenance';

  @override
  String get operationSparePartSale => 'Spare Part Sale';

  @override
  String get operationOilChange => 'Oil Change';

  @override
  String get analyticsAndReports => 'Analytics & Reports';

  @override
  String get noRevenueData => 'No revenue data.';

  @override
  String get noInventoryData => 'No inventory data.';

  @override
  String soldQuantity(String quantity) {
    return 'Sold: $quantity';
  }

  @override
  String get noCustomerData => 'No customer data.';

  @override
  String customerStats(String repairs, String debt) {
    return 'Repairs: $repairs | Debt: $debt';
  }

  @override
  String errorMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get scanBarcode => 'Scan Barcode';

  @override
  String get oilCost => 'Oil Cost';

  @override
  String get oilType => 'Oil Type';

  @override
  String get selectedParts => 'Selected Parts';

  @override
  String get oilDetails => 'Oil Details';

  @override
  String get saveJsonBackup => 'Save JSON database backup file';

  @override
  String get restoreFromJson => 'Restore database from JSON file';

  @override
  String get alignBarcode => 'Align barcode within the frame';

  @override
  String get generateBarcode => 'Generate Barcode';

  @override
  String get debt => 'Debt';

  @override
  String get payments => 'Payments';

  @override
  String get addPayment => 'Add Payment';

  @override
  String get amount => 'Amount';

  @override
  String get revenueOverTime => 'Revenue Over Time';

  @override
  String get topPerformingInventory => 'Top Performing Inventory';

  @override
  String get topCustomers => 'Top Customers';

  @override
  String get total => 'Total';

  @override
  String get analyticsLoadError => 'An error occurred while loading analytics';

  @override
  String get notificationsSettings => 'Notifications';

  @override
  String get debtNotifications => 'Debt Notifications';

  @override
  String get debtNotificationsDesc => 'Alert when debts are due';

  @override
  String get inventoryNotifications => 'Inventory Notifications';

  @override
  String get inventoryNotificationsDesc => 'Alert when inventory is low';

  @override
  String get repairNotifications => 'Repair Notifications';

  @override
  String get repairNotificationsDesc => 'Alert when repairs are completed';

  @override
  String get telegramError => 'Error opening Telegram';

  @override
  String get dataManagement => 'Data Management';

  @override
  String get dangerZone => 'Danger Zone';

  @override
  String get deleteAllWorkshopData => 'Delete All Workshop Data';

  @override
  String get deleteWorkshopDataWarning =>
      'Are you sure you want to delete all workshop data? This action cannot be undone.';

  @override
  String deleteWorkshopDataConfirm(Object word) {
    return 'Type \'$word\' to confirm';
  }

  @override
  String get deleteWord => 'DELETE';

  @override
  String get deleting => 'Deleting...';

  @override
  String get deleteSuccess =>
      'All workshop data has been successfully deleted.';

  @override
  String get deleteFailure => 'Failed to delete workshop data.';

  @override
  String get confirmDelete => 'Confirm Delete';

  @override
  String get scheduled => 'Scheduled';

  @override
  String get noScheduledPayments => 'No scheduled payments';

  @override
  String get paymentConfirmed => 'Payment confirmed';

  @override
  String scheduledPaymentsWithCount(int count) {
    return 'Scheduled Payments ($count)';
  }

  @override
  String get paymentReminderTitle => 'Payment Reminder';

  @override
  String paymentReminderBody(String amount, String customerName) {
    return 'A payment of $amount is due tomorrow for $customerName';
  }

  @override
  String get paymentDueTodayTitle => 'Payment Due Today';

  @override
  String paymentDueTodayBody(String amount, String customerName) {
    return 'A payment of $amount is due today for $customerName';
  }

  @override
  String get paymentOverdueTitle => 'Payment Overdue';

  @override
  String paymentOverdueBody(String amount, String customerName) {
    return 'A payment of $amount is overdue for $customerName';
  }

  @override
  String get lowStockAlertTitle => 'Low Stock Alert';

  @override
  String lowStockAlertBody(String itemName, String quantity) {
    return '$itemName is running low on stock ($quantity remaining).';
  }
}
