// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Fawateer';

  @override
  String get tagline => 'Your receipts arrive automatically';

  @override
  String get otherLanguage => 'العربية';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get fullName => 'Full name';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get login => 'Log in';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get createAccount => 'Create account';

  @override
  String get createAccountTitle => 'Create your account';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get errorRequired => 'This field is required';

  @override
  String get errorEmailInvalid => 'Enter a valid email address';

  @override
  String get errorPasswordShort => 'Password must be at least 8 characters';

  @override
  String get errorPasswordsDontMatch => 'Passwords do not match';

  @override
  String get errorNoConnection =>
      'Cannot reach the Fawateer server. Check your connection and try again.';

  @override
  String get errorWrongLogin => 'Email or password is incorrect.';

  @override
  String get errorLocked =>
      'Your account is locked for 15 minutes after 5 wrong attempts.';

  @override
  String get errorEmailTaken => 'This email is already registered.';

  @override
  String get errorSessionExpired =>
      'Your session has ended. Please log in again.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get retry => 'Try again';

  @override
  String get consentTitle => 'Before we start';

  @override
  String get consentIntro =>
      'Fawateer brings your receipts to you automatically. Here is exactly what is shared and who can see it.';

  @override
  String get consentWhatTitle => 'What we receive';

  @override
  String get consentWhatBody =>
      'The store name, items, prices, VAT and date of each card purchase.';

  @override
  String get consentWhoTitle => 'Who sees it';

  @override
  String get consentWhoBody =>
      'Only you and Fawateer. A neutral Hub removes your name, phone number and card details before anything reaches us.';

  @override
  String get consentSensitiveTitle => 'Sensitive items stay private';

  @override
  String get consentSensitiveBody =>
      'Names of sensitive items are encrypted. Only your phone can read them, not even Fawateer\'s server.';

  @override
  String get consentAiTitle => 'Smart organization';

  @override
  String get consentAiBody =>
      'AI sorts your spending into categories and finds warranty and return dates. Sensitive items are never sent to the AI.';

  @override
  String get consentCheckbox =>
      'I have read and agree to share my receipts as described above, in line with the Personal Data Protection Law (PDPL).';

  @override
  String get continueButton => 'Continue';

  @override
  String get tabHome => 'Home';

  @override
  String get tabReceipts => 'Receipts';

  @override
  String get tabAnalytics => 'Analytics';

  @override
  String get tabNotifications => 'Notifications';

  @override
  String get tabProfile => 'Profile';

  @override
  String get homeGreeting => 'Hello';

  @override
  String homeGreetingName(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeEmptyTitle => 'No receipts yet';

  @override
  String get homeEmptyBody =>
      'Pay by card at a partner store and your receipt appears here automatically, or add a paper receipt yourself.';

  @override
  String get thisMonthSpending => 'Spent this month';

  @override
  String moreThanLastMonth(String percent) {
    return '$percent more than last month';
  }

  @override
  String lessThanLastMonth(String percent) {
    return '$percent less than last month';
  }

  @override
  String get sameAsLastMonth => 'Same as last month';

  @override
  String lastMonthAmount(String amount) {
    return 'Last month $amount';
  }

  @override
  String get addPaperReceipt => 'Add a paper receipt';

  @override
  String get viewAll => 'View all';

  @override
  String get byCategoryTitle => 'By category';

  @override
  String get noSpendingThisMonth => 'No spending this month yet.';

  @override
  String get upcomingDeadlinesTitle => 'Upcoming deadlines';

  @override
  String get recentReceiptsTitle => 'Recent receipts';

  @override
  String get warranty => 'Warranty';

  @override
  String get returnPeriod => 'Return period';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'Ends today',
    );
    return '$_temp0';
  }

  @override
  String get expired => 'Ended';

  @override
  String endsOn(String date) {
    return 'Ends $date';
  }

  @override
  String get receiptsEmptyTitle => 'Your receipts will appear here';

  @override
  String get receiptsEmptyBody =>
      'Organized by month, categorized and easy to search.';

  @override
  String get searchHint => 'Search by store or item';

  @override
  String get filterCategory => 'Category';

  @override
  String get filterSource => 'Source';

  @override
  String get filterDate => 'Date';

  @override
  String get filterAll => 'All';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get noMatchingReceipts => 'No receipts match your search.';

  @override
  String get sourceZeroTouch => 'Automatic';

  @override
  String get sourceScanned => 'Scanned';

  @override
  String get sourceManual => 'Manual';

  @override
  String get receiptDetailsTitle => 'Receipt details';

  @override
  String get itemsTitle => 'Items';

  @override
  String get subtotal => 'Subtotal';

  @override
  String vat(String rate) {
    return 'VAT ($rate)';
  }

  @override
  String get total => 'Total';

  @override
  String get category => 'Category';

  @override
  String get change => 'Change';

  @override
  String get chooseCategory => 'Choose a category';

  @override
  String get categoryUpdated => 'Category updated';

  @override
  String get protectedItem => 'Private item';

  @override
  String get lockedItemHint => 'Can\'t be read on this phone';

  @override
  String get privateProtectionTitle => 'Private purchases protection';

  @override
  String get privateProtectionOn =>
      'On: their names can only be read on your phone';

  @override
  String get privateProtectionPending => 'Turning on…';

  @override
  String get protectedItemHint => 'Readable only on your phone';

  @override
  String get openReceipt => 'Open';

  @override
  String get deadlinesTitle => 'Warranty & return';

  @override
  String get moreInfoTitle => 'More information';

  @override
  String get vatNumber => 'VAT number';

  @override
  String get invoiceNumber => 'Invoice number';

  @override
  String get branch => 'Branch';

  @override
  String get paymentMethod => 'Payment';

  @override
  String get categoryFood => 'Food';

  @override
  String get categoryGroceries => 'Groceries';

  @override
  String get categoryElectronics => 'Electronics';

  @override
  String get categoryHealthcare => 'Healthcare';

  @override
  String get categoryClothing => 'Clothing';

  @override
  String get categoryHome => 'Home';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categoryPersonalCare => 'Personal care';

  @override
  String get categoryOther => 'Other';

  @override
  String get categoryUncategorized => 'Uncategorized';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get period3Months => '3 months';

  @override
  String get period6Months => '6 months';

  @override
  String get periodYear => 'Year';

  @override
  String get previousPeriod => 'Previous';

  @override
  String get nextPeriod => 'Next';

  @override
  String get totalSpending => 'Total spending';

  @override
  String receiptsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count receipts',
      one: '1 receipt',
      zero: 'No receipts',
    );
    return '$_temp0';
  }

  @override
  String moreThanPrevious(String percent) {
    return '$percent more than the previous period';
  }

  @override
  String lessThanPrevious(String percent) {
    return '$percent less than the previous period';
  }

  @override
  String get sameAsPrevious => 'Same as the previous period';

  @override
  String get spendingByCategory => 'Spending by category';

  @override
  String get trendByDay => 'Spending per day';

  @override
  String get trendLast6Months => 'Last 6 months';

  @override
  String get trendByMonth => 'Spending per month';

  @override
  String get topMerchants => 'Top merchants';

  @override
  String get noSpendingInPeriod => 'No spending in this period.';

  @override
  String get notificationsEmptyTitle => 'No notifications';

  @override
  String get notificationsEmptyBody =>
      'We will tell you when a new receipt arrives or a deadline is close.';

  @override
  String get profileLanguage => 'Language';

  @override
  String get currentLanguageName => 'English';

  @override
  String get linkedCard => 'Linked card';

  @override
  String get cardLinked => 'Linked through your bank';

  @override
  String get cardNotLinked => 'No card linked yet';

  @override
  String get notificationsSection => 'Notifications';

  @override
  String get privacySection => 'Card and privacy';

  @override
  String get settingsSection => 'Preferences';

  @override
  String get appVersion => 'Fawateer · version 1.0 · IMSIU graduation project';

  @override
  String get notifyNewReceipts => 'New receipts';

  @override
  String get notifyDeadlines => 'Warranty & return reminders';

  @override
  String get logout => 'Log out';

  @override
  String get addReceipt => 'Add receipt';

  @override
  String get addReceiptTitle => 'Add a receipt';

  @override
  String get editReceiptTitle => 'Edit receipt';

  @override
  String get edit => 'Edit';

  @override
  String get scanCardTitle => 'Have a paper receipt?';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get choosePhoto => 'Choose photo';

  @override
  String get readingReceipt => 'Reading your receipt…';

  @override
  String get readingDone =>
      'Done! Check the fields below and fix anything that is wrong.';

  @override
  String get receiptInfoTitle => 'Receipt details';

  @override
  String get merchantNameLabel => 'Store name *';

  @override
  String get dateLabel => 'Date *';

  @override
  String get timeLabel => 'Time';

  @override
  String get categoryAutomatic => 'Automatic (the AI chooses)';

  @override
  String get itemNameLabel => 'Item name *';

  @override
  String get quantityLabel => 'Qty *';

  @override
  String get priceLabel => 'Unit price *';

  @override
  String get addItem => 'Add item';

  @override
  String get removeItem => 'Remove item';

  @override
  String itemsSum(String amount) {
    return 'Items add up to $amount';
  }

  @override
  String get totalLabel => 'Total paid *';

  @override
  String get totalHelper => 'Including VAT';

  @override
  String get requiredHint => '* Required';

  @override
  String get returnPolicyLabel => 'Return policy';

  @override
  String get save => 'Save';

  @override
  String get receiptSaved => 'Receipt saved';

  @override
  String get receiptUpdated => 'Receipt updated';

  @override
  String get receiptPhoto => 'Receipt photo';

  @override
  String get errorAmount => 'Enter a valid amount, e.g. 12.50';

  @override
  String get errorQuantity => 'Enter a whole number';

  @override
  String get errorFutureDate => 'The date cannot be in the future';

  @override
  String get errorPhotoNotRead =>
      'We couldn\'t read a receipt in this photo. Try again in better light, or type it below.';

  @override
  String get errorAiBusy =>
      'The AI service is busy right now. Try again in a minute, or type the receipt below.';

  @override
  String get errorPhotoTooLarge =>
      'The photo is too large (the limit is 10 MB).';

  @override
  String get errorNotAPhoto => 'Please choose a photo (JPG, PNG or WebP).';
}
