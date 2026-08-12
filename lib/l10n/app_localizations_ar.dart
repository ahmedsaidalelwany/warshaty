// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'ورشتي';

  @override
  String get appSubtitle => 'نظام إدارة ورش الصيانة أوفلاين';

  @override
  String get dashboard => 'الرئيسية';

  @override
  String get customers => 'العملاء';

  @override
  String get repairs => 'أوامر الصيانة';

  @override
  String get workOrders => 'أوامر الصيانة';

  @override
  String get newWorkOrder => 'أمر صيانة جديد';

  @override
  String get workOrderTab => 'أمر صيانة';

  @override
  String get customerTab => 'عميل';

  @override
  String get addCustomerQuick => 'إضافة عميل (+)';

  @override
  String get inventory => 'المخزن';

  @override
  String get debts => 'الديون والدفعات';

  @override
  String get settings => 'الإعدادات';

  @override
  String get search => 'بحث...';

  @override
  String get all => 'الكل';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get add => 'إضافة';

  @override
  String get confirm => 'تأكيد';

  @override
  String get actions => 'إجراءات';

  @override
  String get notes => 'ملاحظات';

  @override
  String get currency => 'ج.م';

  @override
  String get success => 'تمت العملية بنجاح';

  @override
  String get error => 'حدث خطأ غير متوقع';

  @override
  String get deleteConfirm => 'هل أنت ألكيد من حذف هذا السجل؟';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get tomorrow => 'غداً';

  @override
  String get settled => 'خالص ✅';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'الإنجليزيّة';

  @override
  String get greetingMorning => 'صباح الخير ☀️';

  @override
  String get greetingAfternoon => 'مساء الخير 🌤️';

  @override
  String get greetingEvening => 'مساء الخير 🌙';

  @override
  String get welcomeBack => 'أهلاً بك 👋';

  @override
  String get activeRepairs => 'أوامر شغل قيد التنفيذ';

  @override
  String get todaysRevenue => 'إيراد اليوم';

  @override
  String get todayRevenue => 'إيراد اليوم';

  @override
  String get totalUnpaidDebt => 'إجمالي الديون المتبقية';

  @override
  String get lowStockAlerts => 'تنبيهات نواقص المخزن';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get newRepair => 'امر شغل جديد';

  @override
  String get newCustomer => 'إضافة عميل';

  @override
  String get addInventory => 'إضافة قطعة غيار';

  @override
  String get recentRepairs => 'أحدث أوامر الشغل';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get noActiveRepairs => 'لا توجد أوامر شغل قيد التنفيذ حالياً';

  @override
  String get noLowStockAlerts => 'جميع قطع الغيار متوفرة بشكل ممتاز 🎉';

  @override
  String get customerList => 'دليل العملاء';

  @override
  String get addCustomer => 'إضافة عميل جديد';

  @override
  String get addCustomerTitle => 'إضافة عميل جديد';

  @override
  String get editCustomer => 'تعديل بيانات العميل';

  @override
  String get editCustomerTitle => 'تعديل بيانات العميل';

  @override
  String get searchCustomer => 'البحث في العملاء...';

  @override
  String get noCustomers => 'لم يتم العثور على عملاء';

  @override
  String get customerDetails => 'تفاصيل العميل';

  @override
  String get customerName => 'اسم العميل';

  @override
  String get phone => 'رقم الهاتف';

  @override
  String get address => 'العنوان';

  @override
  String get debtBalance => 'رصيد المديونية';

  @override
  String get totalPaid => 'إجمالي المدفوعات';

  @override
  String get repairHistory => 'سجل أوامر الصيانة';

  @override
  String get paymentHistory => 'سجل الدفعات والمتحصلات';

  @override
  String get noCustomersFound => 'لم يتم العثور على عملاء';

  @override
  String get noRecentRepairs => 'لا يوجد سجل صيانة سابق لهذا العميل';

  @override
  String get customerNotFound => 'لم يتم العثور على ملف العميل';

  @override
  String get customerInitial => 'ع';

  @override
  String get deleteCustomer => 'حذف العميل';

  @override
  String get deleteCustomerTitle => 'حذف العميل؟';

  @override
  String deleteCustomerConfirm(String customerName) {
    return 'هل أنت تأكد من رغبتك في حذف $customerName؟';
  }

  @override
  String get deleteCustomerWarning =>
      'سيؤدي هذا إلى حذف جميع أوامر الصيانة والدفعات والدفعات المجدولة والبيانات المتعلقة بهذا العميل نهائياً.';

  @override
  String get customerDeletedSuccess => 'تم حذف العميل بنجاح';

  @override
  String get customerDeletedError => 'فشل في حذف العميل';

  @override
  String get repairDetails => 'تفاصيل امر الشغل';

  @override
  String get createNewRepair => 'إنشاء امر شغل جديد';

  @override
  String get createRepairTitle => 'إنشاء أمر شغل جديد';

  @override
  String get repairList => 'قائمة أوامر الشغل';

  @override
  String get searchRepair => 'البحث في أوامر الشغل...';

  @override
  String get bikeModel => 'موديل الموتوسيكل';

  @override
  String get bikePlate => 'رقم اللوحة / الشاسيه';

  @override
  String get problemDescription => 'وصف العطل / الصيانة';

  @override
  String get status => 'حالة أمر الشغل';

  @override
  String get statusPending => 'قيد الانتظار';

  @override
  String get statusInProgress => 'قيد التنفيذ';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get statusDelivered => 'تم التسليم';

  @override
  String get partsCost => 'إجمالي قطع الغيار';

  @override
  String get laborCost => 'مصنعية الصيانة / المصاريف';

  @override
  String get totalCost => 'الإجمالي الكلي';

  @override
  String get paidAmount => 'المبلغ المدفوع';

  @override
  String get remainingAmount => 'المبلغ المتبقي (دين)';

  @override
  String get selectCustomer => 'اختر العميل';

  @override
  String get addPart => 'إضافة قطعة غيار لأمر الشغل';

  @override
  String get addPartToRepair => 'إضافة قطعة غيار لأمر الشغل';

  @override
  String get selectPart => 'اختر قطعة الغيار';

  @override
  String get usedParts => 'قطع الغيار المستهلكة';

  @override
  String get quantity => 'الكمية';

  @override
  String get unitPrice => 'سعر الوحدة';

  @override
  String get repairNotFound => 'لم يتم العثور على امر الشغل';

  @override
  String get noPartsRecorded => 'لم يتم إضافة قطع غيار لهذا الأمر';

  @override
  String get partName => 'اسم قطعة الغيار';

  @override
  String get partCode => 'كود القطعة / SKU';

  @override
  String get partNumber => 'كود القطعة / SKU';

  @override
  String get stockQuantity => 'الكمية بالمخزن';

  @override
  String get currentStock => 'الكمية بالمخزن';

  @override
  String get minStockAlert => 'حد التنبيه بالنواقص';

  @override
  String get minQuantity => 'حد التنبيه بالنواقص';

  @override
  String get buyPrice => 'سعر الشراء';

  @override
  String get purchasePrice => 'سعر الشراء';

  @override
  String get sellPrice => 'سعر البيع';

  @override
  String get sellingPrice => 'سعر البيع';

  @override
  String get addPartTitle => 'إضافة قطعة غيار جديدة';

  @override
  String get editPartTitle => 'تعديل قطعة الغيار';

  @override
  String get adjustStock => 'تعديل كمية المخزون';

  @override
  String get lowStockWarning => 'تنبيه نقص المخزون';

  @override
  String get inStock => 'المتوفر بالمخزن';

  @override
  String get noPartsFound => 'لا توجد قطع غيار بالمخزن';

  @override
  String get noInventory => 'لا توجد قطع غيار بالمخزن';

  @override
  String get searchInventory => 'البحث في المخزن...';

  @override
  String get customerDebts => 'ملخص ديون العملاء';

  @override
  String get recordPayment => 'تسجيل دفعة نقدية';

  @override
  String get paymentAmount => 'مبلغ الدفعة';

  @override
  String get paymentSuccess => 'تم تسجيل الدفعة بنجاح';

  @override
  String get pendingPayments => 'ديون معلقة (غير مسددة)';

  @override
  String get paidDebts => 'حسابات مسددة بالكامل';

  @override
  String get paymentStatus => 'نوع الدفعة';

  @override
  String get paidInFull => 'سداد بالكامل (تصفية)';

  @override
  String get partialPayment => 'دفعة جزئية';

  @override
  String get noPendingDebts => 'لا توجد ديون معلقة 🎉';

  @override
  String get noSettledAccounts => 'لا توجد حسابات مسددة بعد';

  @override
  String get noPaymentHistory => 'لا يوجد سجل دفعات سابق';

  @override
  String get noPaymentsRecorded => 'لم يتم تسجيل أي دفعات لهذا الملف';

  @override
  String get fullSettlement => 'تصفية حساب بالكامل';

  @override
  String get partialPaymentNote => 'دفعة جزئية';

  @override
  String get paymentReceived => 'تم استلام دفعة';

  @override
  String get workshopInfo => 'بيانات الورشة';

  @override
  String get workshopName => 'اسم الورشة';

  @override
  String get workshopPhone => 'هاتف الورشة';

  @override
  String get workshopAddress => 'عنوان الورشة';

  @override
  String get appPreferences => 'تفضيلات التطبيق';

  @override
  String get language => 'لغة التطبيق';

  @override
  String get theme => 'المظهر / الثيم';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'الوضع الفاتح';

  @override
  String get themeDark => 'الوضع الداكن';

  @override
  String get daylightSaving => 'التوقيت الصيفي (DST)';

  @override
  String get dstDescription => 'تقديم الوقت بمقدار ساعة واحدة (+1)';

  @override
  String get timezone => '';

  @override
  String get timezoneDescription => '';

  @override
  String get currentTime => 'الوقت الحالي';

  @override
  String get backupRestore => 'النسخ الاحتياطي واستعادة البيانات';

  @override
  String get backupData => 'تصدير نسخة احتياطية (JSON)';

  @override
  String get restoreData => 'استعادة البيانات (JSON)';

  @override
  String get exportBackup => 'تصدير نسخة احتياطية (JSON)';

  @override
  String get importBackup => 'استعادة نسخة احتياطية (JSON)';

  @override
  String get backupSuccess => 'تم تصدير النسخة الاحتياطية بنجاح';

  @override
  String get importSuccess => 'تم استعادة البيانات بنجاح';

  @override
  String get restoreSuccess => 'تم استعادة البيانات بنجاح';

  @override
  String get restoreWarning =>
      'استعادة البيانات ستقوم باستبدال البيانات الحالية تماماً. هل تريد الاستمرار؟';

  @override
  String get contactDeveloper => 'للتواصل مع المطور اضغط هنا';

  @override
  String get about => 'عن التطبيق';

  @override
  String get aboutApp => 'عن التطبيق';

  @override
  String get appVersion => 'الإصدار 1.0.0 (النسخة الإنتاجية)';

  @override
  String get aboutDescription =>
      'تطبيق ورشتي هو نظام احترافي أوفلاين لإدارة ورش صيانة الموتوسيكلات والدراجات النارية مصمم خصيصاً لأصحاب الورش والفنيين.';

  @override
  String get appDescription => 'نظام إدارة ورش صيانة الدراجات النارية أوفلاين';

  @override
  String get developerInfo => 'تطوير بواسطة أحمد سعيد العلواني';

  @override
  String get copyright => '© 2026 ورشتي. جميع الحقوق محفوظة.';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get requiredField => 'هذا الحقل مطلوب';

  @override
  String get invalidNumber => 'برجاء ادخال رقم صحيح وموجب';

  @override
  String get insufficientStock => 'الكمية المطلوبة غير متوفرة بالمخزن';

  @override
  String get more => 'المزيد';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get analytics => 'التحليلات';

  @override
  String get noNotifications => 'لا توجد إشعارات';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get goodMorning => 'صباح الخير';

  @override
  String get goodAfternoon => 'مساء الخير';

  @override
  String get goodEvening => 'مساء الخير';

  @override
  String get operationMaintenance => 'صيانة';

  @override
  String get operationSparePartSale => 'بيع قطعة غيار';

  @override
  String get operationOilChange => 'تغيير زيت';

  @override
  String get analyticsAndReports => 'التحليلات والتقارير';

  @override
  String get noRevenueData => 'لا توجد بيانات إيرادات.';

  @override
  String get noInventoryData => 'لا توجد بيانات مخزون.';

  @override
  String soldQuantity(String quantity) {
    return 'المباع: $quantity';
  }

  @override
  String get noCustomerData => 'لا توجد بيانات عملاء.';

  @override
  String customerStats(String repairs, String debt) {
    return 'الإصلاحات: $repairs | الديون: $debt';
  }

  @override
  String errorMessage(String message) {
    return 'خطأ: $message';
  }

  @override
  String get scanBarcode => 'مسح الباركود';

  @override
  String get oilCost => 'تكلفة الزيت';

  @override
  String get oilType => 'نوع الزيت';

  @override
  String get selectedParts => 'القطع المحددة';

  @override
  String get oilDetails => 'تفاصيل الزيت';

  @override
  String get saveJsonBackup => 'حفظ نسخة احتياطية من قاعدة البيانات JSON';

  @override
  String get restoreFromJson => 'استعادة قاعدة البيانات من ملف JSON';

  @override
  String get alignBarcode => 'قم بمحاذاة الباركود داخل الإطار';

  @override
  String get generateBarcode => 'توليد باركود';

  @override
  String get debt => 'الدين';

  @override
  String get payments => 'المدفوعات';

  @override
  String get addPayment => 'إضافة دفعة';

  @override
  String get amount => 'المبلغ';

  @override
  String get revenueOverTime => 'الإيرادات بمرور الوقت';

  @override
  String get topPerformingInventory => 'أفضل أداء للمخزون';

  @override
  String get topCustomers => 'أفضل العملاء';

  @override
  String get total => 'الإجمالي';

  @override
  String get analyticsLoadError => 'حدث خطأ أثناء تحميل التحليلات';

  @override
  String get notificationsSettings => 'الإشعارات';

  @override
  String get debtNotifications => 'إشعارات الديون';

  @override
  String get debtNotificationsDesc => 'تنبيه عند حلول موعد سداد الديون';

  @override
  String get inventoryNotifications => 'إشعارات المخزون';

  @override
  String get inventoryNotificationsDesc =>
      'تنبيه عند انخفاض المخزون عن الحد الأدنى';

  @override
  String get repairNotifications => 'إشعارات الصيانة';

  @override
  String get repairNotificationsDesc => 'تنبيه عند اكتمال الصيانة';

  @override
  String get telegramError => 'خطأ في فتح Telegram';

  @override
  String get dataManagement => 'إدارة البيانات';

  @override
  String get dangerZone => 'منطقة الخطر';

  @override
  String get deleteAllWorkshopData => 'حذف جميع بيانات الورشة';

  @override
  String get deleteWorkshopDataWarning =>
      'هل أنت متأكد أنك تريد حذف جميع بيانات الورشة؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String deleteWorkshopDataConfirm(Object word) {
    return 'اكتب \'$word\' للتأكيد';
  }

  @override
  String get deleteWord => 'حذف';

  @override
  String get deleting => 'جاري الحذف...';

  @override
  String get deleteSuccess => 'تم حذف جميع بيانات الورشة بنجاح.';

  @override
  String get deleteFailure => 'فشل في حذف بيانات الورشة.';

  @override
  String get confirmDelete => 'تأكيد الحذف';

  @override
  String get scheduled => 'مجدولة';

  @override
  String get noScheduledPayments => 'لا توجد دفعات مجدولة';

  @override
  String get paymentConfirmed => 'تم تأكيد الدفعة';

  @override
  String scheduledPaymentsWithCount(int count) {
    return 'الدفعات المجدولة ($count)';
  }

  @override
  String get paymentReminderTitle => 'تذكير بدفعة مستحقة';

  @override
  String paymentReminderBody(String amount, String customerName) {
    return 'دفعة بقيمة $amount مستحقة غداً للسيد $customerName';
  }

  @override
  String get paymentDueTodayTitle => 'دفعة مستحقة اليوم';

  @override
  String paymentDueTodayBody(String amount, String customerName) {
    return 'دفعة بقيمة $amount مستحقة اليوم للسيد $customerName';
  }

  @override
  String get paymentOverdueTitle => 'دفعة متأخرة';

  @override
  String paymentOverdueBody(String amount, String customerName) {
    return 'دفعة بقيمة $amount متأخرة للسيد $customerName';
  }

  @override
  String get lowStockAlertTitle => 'تنبيه نقص المخزون';

  @override
  String lowStockAlertBody(String itemName, String quantity) {
    return 'الصنف $itemName يوشك على النفاد (المتبقي $quantity).';
  }
}
