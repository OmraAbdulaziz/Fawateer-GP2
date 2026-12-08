// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'فواتير';

  @override
  String get tagline => 'فواتيرك تصلك تلقائيًا';

  @override
  String get otherLanguage => 'English';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get noAccount => 'ليس لديك حساب؟';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get createAccountTitle => 'أنشئ حسابك';

  @override
  String get haveAccount => 'لديك حساب بالفعل؟';

  @override
  String get errorRequired => 'هذا الحقل مطلوب';

  @override
  String get errorEmailInvalid => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get errorPasswordShort => 'يجب ألا تقل كلمة المرور عن 8 أحرف';

  @override
  String get errorPasswordsDontMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get errorNoConnection =>
      'تعذّر الاتصال بخادم فواتير. تحقّق من الاتصال وحاول مرة أخرى.';

  @override
  String get errorWrongLogin => 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errorLocked => 'تم قفل حسابك لمدة 15 دقيقة بعد 5 محاولات خاطئة.';

  @override
  String get errorEmailTaken => 'هذا البريد الإلكتروني مسجّل مسبقًا.';

  @override
  String get errorSessionExpired =>
      'انتهت الجلسة، الرجاء تسجيل الدخول مرة أخرى.';

  @override
  String get errorGeneric => 'حدث خطأ ما، حاول مرة أخرى.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get consentTitle => 'قبل أن نبدأ';

  @override
  String get consentIntro =>
      'يوصل لك تطبيق فواتير فواتيرك تلقائيًا. هذا بالضبط ما تتم مشاركته ومن يطّلع عليه.';

  @override
  String get consentWhatTitle => 'ما الذي نستلمه';

  @override
  String get consentWhatBody =>
      'اسم المتجر والمنتجات والأسعار والضريبة وتاريخ كل عملية شراء بالبطاقة.';

  @override
  String get consentWhoTitle => 'من يطّلع عليها';

  @override
  String get consentWhoBody =>
      'أنت وفواتير فقط. يحذف وسيط محايد (Hub) اسمك ورقم جوالك وبيانات بطاقتك قبل أن يصلنا أي شيء.';

  @override
  String get consentSensitiveTitle => 'المنتجات الحساسة تبقى خاصة';

  @override
  String get consentSensitiveBody =>
      'تُشفَّر أسماء المنتجات الحساسة، ولا يستطيع قراءتها إلا جوالك، ولا حتى خادم فواتير.';

  @override
  String get consentAiTitle => 'تنظيم ذكي';

  @override
  String get consentAiBody =>
      'يصنّف الذكاء الاصطناعي مصروفاتك ويستخرج مواعيد الضمان والاسترجاع، ولا تُرسل إليه المنتجات الحساسة أبدًا.';

  @override
  String get consentCheckbox =>
      'قرأت وأوافق على مشاركة فواتيري كما هو موضح أعلاه، وفق نظام حماية البيانات الشخصية.';

  @override
  String get continueButton => 'متابعة';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabReceipts => 'الفواتير';

  @override
  String get tabAnalytics => 'التحليلات';

  @override
  String get tabNotifications => 'الإشعارات';

  @override
  String get tabProfile => 'حسابي';

  @override
  String get homeGreeting => 'مرحبًا';

  @override
  String homeGreetingName(String name) {
    return 'مرحبًا، $name';
  }

  @override
  String get homeEmptyTitle => 'لا توجد فواتير بعد';

  @override
  String get homeEmptyBody =>
      'ادفع بالبطاقة في متجر مشارك وستظهر فاتورتك هنا تلقائيًا، أو أضف فاتورة ورقية بنفسك.';

  @override
  String get thisMonthSpending => 'مصروف هذا الشهر';

  @override
  String moreThanLastMonth(String percent) {
    return 'أكثر من الشهر الماضي بنسبة $percent';
  }

  @override
  String lessThanLastMonth(String percent) {
    return 'أقل من الشهر الماضي بنسبة $percent';
  }

  @override
  String get sameAsLastMonth => 'مثل الشهر الماضي';

  @override
  String lastMonthAmount(String amount) {
    return 'الشهر الماضي $amount';
  }

  @override
  String get addPaperReceipt => 'إضافة فاتورة ورقية';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get byCategoryTitle => 'حسب الفئة';

  @override
  String get noSpendingThisMonth => 'لا توجد مصروفات هذا الشهر بعد.';

  @override
  String get upcomingDeadlinesTitle => 'مواعيد قريبة';

  @override
  String get recentReceiptsTitle => 'آخر الفواتير';

  @override
  String get warranty => 'الضمان';

  @override
  String get returnPeriod => 'مهلة الاسترجاع';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'باقي $count يوم',
      many: 'باقي $count يومًا',
      few: 'باقي $count أيام',
      two: 'باقي يومان',
      one: 'باقي يوم',
      zero: 'ينتهي اليوم',
    );
    return '$_temp0';
  }

  @override
  String get expired => 'انتهى';

  @override
  String endsOn(String date) {
    return 'ينتهي في $date';
  }

  @override
  String get receiptsEmptyTitle => 'ستظهر فواتيرك هنا';

  @override
  String get receiptsEmptyBody => 'مرتبة حسب الشهر ومصنّفة وسهلة البحث.';

  @override
  String get searchHint => 'ابحث باسم المتجر أو المنتج';

  @override
  String get filterCategory => 'الفئة';

  @override
  String get filterSource => 'المصدر';

  @override
  String get filterDate => 'التاريخ';

  @override
  String get filterAll => 'الكل';

  @override
  String get clearFilters => 'مسح الفلاتر';

  @override
  String get noMatchingReceipts => 'لا توجد فواتير مطابقة للبحث.';

  @override
  String get sourceZeroTouch => 'تلقائية';

  @override
  String get sourceScanned => 'ممسوحة';

  @override
  String get sourceManual => 'يدوية';

  @override
  String get receiptDetailsTitle => 'تفاصيل الفاتورة';

  @override
  String get itemsTitle => 'المنتجات';

  @override
  String get subtotal => 'المجموع قبل الضريبة';

  @override
  String vat(String rate) {
    return 'ضريبة القيمة المضافة ($rate)';
  }

  @override
  String get total => 'الإجمالي';

  @override
  String get category => 'الفئة';

  @override
  String get change => 'تغيير';

  @override
  String get chooseCategory => 'اختر الفئة';

  @override
  String get categoryUpdated => 'تم تحديث الفئة';

  @override
  String get protectedItem => 'منتج خاص';

  @override
  String get lockedItemHint => 'لا يمكن قراءته على هذا الجوال';

  @override
  String get privateProtectionTitle => 'حماية المشتريات الخاصة';

  @override
  String get privateProtectionOn => 'مفعّلة: أسماؤها لا تُقرأ إلا على جوالك';

  @override
  String get privateProtectionPending => 'جارٍ التفعيل…';

  @override
  String get protectedItemHint => 'لا يمكن قراءته إلا على جوالك';

  @override
  String get openReceipt => 'فتح';

  @override
  String get deadlinesTitle => 'الضمان والاسترجاع';

  @override
  String get moreInfoTitle => 'معلومات إضافية';

  @override
  String get vatNumber => 'الرقم الضريبي';

  @override
  String get invoiceNumber => 'رقم الفاتورة';

  @override
  String get branch => 'الفرع';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get categoryFood => 'مطاعم ومقاهي';

  @override
  String get categoryGroceries => 'بقالة';

  @override
  String get categoryElectronics => 'إلكترونيات';

  @override
  String get categoryHealthcare => 'صحة';

  @override
  String get categoryClothing => 'ملابس';

  @override
  String get categoryHome => 'المنزل';

  @override
  String get categoryTransport => 'مواصلات';

  @override
  String get categoryEntertainment => 'ترفيه';

  @override
  String get categoryPersonalCare => 'عناية شخصية';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get categoryUncategorized => 'غير مصنّفة';

  @override
  String get periodWeek => 'أسبوع';

  @override
  String get periodMonth => 'شهر';

  @override
  String get period3Months => '3 أشهر';

  @override
  String get period6Months => '6 أشهر';

  @override
  String get periodYear => 'سنة';

  @override
  String get previousPeriod => 'السابق';

  @override
  String get nextPeriod => 'التالي';

  @override
  String get totalSpending => 'إجمالي المصروف';

  @override
  String receiptsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فاتورة',
      many: '$count فاتورة',
      few: '$count فواتير',
      two: 'فاتورتان',
      one: 'فاتورة واحدة',
      zero: 'لا توجد فواتير',
    );
    return '$_temp0';
  }

  @override
  String moreThanPrevious(String percent) {
    return 'أكثر من الفترة السابقة بنسبة $percent';
  }

  @override
  String lessThanPrevious(String percent) {
    return 'أقل من الفترة السابقة بنسبة $percent';
  }

  @override
  String get sameAsPrevious => 'مثل الفترة السابقة';

  @override
  String get spendingByCategory => 'المصروف حسب الفئة';

  @override
  String get trendByDay => 'المصروف حسب اليوم';

  @override
  String get trendLast6Months => 'آخر 6 أشهر';

  @override
  String get trendByMonth => 'المصروف حسب الشهر';

  @override
  String get topMerchants => 'أعلى المتاجر';

  @override
  String get noSpendingInPeriod => 'لا توجد مصروفات في هذه الفترة.';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات';

  @override
  String get notificationsEmptyBody =>
      'سننبهك عند وصول فاتورة جديدة أو اقتراب موعد مهم.';

  @override
  String get profileLanguage => 'اللغة';

  @override
  String get currentLanguageName => 'العربية';

  @override
  String get linkedCard => 'البطاقة المرتبطة';

  @override
  String get cardLinked => 'مرتبطة عبر البنك';

  @override
  String get cardNotLinked => 'لا توجد بطاقة مرتبطة';

  @override
  String get notificationsSection => 'الإشعارات';

  @override
  String get privacySection => 'البطاقة والخصوصية';

  @override
  String get settingsSection => 'التفضيلات';

  @override
  String get appVersion => 'فواتير · الإصدار 1.0 · مشروع تخرج، جامعة الإمام';

  @override
  String get notifyNewReceipts => 'الفواتير الجديدة';

  @override
  String get notifyDeadlines => 'تذكير الضمان والاسترجاع';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get addReceipt => 'إضافة فاتورة';

  @override
  String get addReceiptTitle => 'إضافة فاتورة';

  @override
  String get editReceiptTitle => 'تعديل الفاتورة';

  @override
  String get edit => 'تعديل';

  @override
  String get scanCardTitle => 'لديك فاتورة ورقية؟';

  @override
  String get takePhoto => 'تصوير';

  @override
  String get choosePhoto => 'اختيار صورة';

  @override
  String get readingReceipt => 'جارٍ قراءة الفاتورة…';

  @override
  String get readingDone => 'تم! راجع الحقول أدناه وصحّح أي خطأ.';

  @override
  String get receiptInfoTitle => 'بيانات الفاتورة';

  @override
  String get merchantNameLabel => 'اسم المتجر *';

  @override
  String get dateLabel => 'التاريخ *';

  @override
  String get timeLabel => 'الوقت';

  @override
  String get categoryAutomatic => 'تلقائي (يختارها الذكاء الاصطناعي)';

  @override
  String get itemNameLabel => 'اسم المنتج *';

  @override
  String get quantityLabel => 'الكمية *';

  @override
  String get priceLabel => 'سعر الوحدة *';

  @override
  String get addItem => 'إضافة منتج';

  @override
  String get removeItem => 'حذف المنتج';

  @override
  String itemsSum(String amount) {
    return 'مجموع المنتجات $amount';
  }

  @override
  String get totalLabel => 'الإجمالي المدفوع *';

  @override
  String get totalHelper => 'شامل الضريبة';

  @override
  String get requiredHint => '* حقل مطلوب';

  @override
  String get returnPolicyLabel => 'سياسة الاسترجاع';

  @override
  String get save => 'حفظ';

  @override
  String get receiptSaved => 'تم حفظ الفاتورة';

  @override
  String get receiptUpdated => 'تم تحديث الفاتورة';

  @override
  String get receiptPhoto => 'صورة الفاتورة';

  @override
  String get errorAmount => 'أدخل مبلغًا صحيحًا، مثل 12.50';

  @override
  String get errorQuantity => 'أدخل عددًا صحيحًا';

  @override
  String get errorFutureDate => 'لا يمكن أن يكون التاريخ في المستقبل';

  @override
  String get errorPhotoNotRead =>
      'تعذّرت قراءة فاتورة في هذه الصورة. جرّب مرة أخرى بإضاءة أفضل، أو اكتبها في الأسفل.';

  @override
  String get errorAiBusy =>
      'خدمة الذكاء الاصطناعي مشغولة الآن. حاول بعد دقيقة، أو اكتب الفاتورة في الأسفل.';

  @override
  String get errorPhotoTooLarge => 'الصورة كبيرة جدًا (الحد 10 ميجابايت).';

  @override
  String get errorNotAPhoto => 'اختر صورة بصيغة JPG أو PNG أو WebP.';
}
