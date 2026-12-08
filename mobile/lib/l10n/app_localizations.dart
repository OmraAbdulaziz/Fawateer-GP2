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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
  /// **'Fawateer'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Your receipts arrive automatically'**
  String get tagline;

  /// No description provided for @otherLanguage.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get otherLanguage;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccount;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @createAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createAccountTitle;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @errorRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get errorRequired;

  /// No description provided for @errorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get errorEmailInvalid;

  /// No description provided for @errorPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get errorPasswordShort;

  /// No description provided for @errorPasswordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get errorPasswordsDontMatch;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the Fawateer server. Check your connection and try again.'**
  String get errorNoConnection;

  /// No description provided for @errorWrongLogin.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get errorWrongLogin;

  /// No description provided for @errorLocked.
  ///
  /// In en, this message translates to:
  /// **'Your account is locked for 15 minutes after 5 wrong attempts.'**
  String get errorLocked;

  /// No description provided for @errorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered.'**
  String get errorEmailTaken;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please log in again.'**
  String get errorSessionExpired;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before we start'**
  String get consentTitle;

  /// No description provided for @consentIntro.
  ///
  /// In en, this message translates to:
  /// **'Fawateer brings your receipts to you automatically. Here is exactly what is shared and who can see it.'**
  String get consentIntro;

  /// No description provided for @consentWhatTitle.
  ///
  /// In en, this message translates to:
  /// **'What we receive'**
  String get consentWhatTitle;

  /// No description provided for @consentWhatBody.
  ///
  /// In en, this message translates to:
  /// **'The store name, items, prices, VAT and date of each card purchase.'**
  String get consentWhatBody;

  /// No description provided for @consentWhoTitle.
  ///
  /// In en, this message translates to:
  /// **'Who sees it'**
  String get consentWhoTitle;

  /// No description provided for @consentWhoBody.
  ///
  /// In en, this message translates to:
  /// **'Only you and Fawateer. A neutral Hub removes your name, phone number and card details before anything reaches us.'**
  String get consentWhoBody;

  /// No description provided for @consentSensitiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Sensitive items stay private'**
  String get consentSensitiveTitle;

  /// No description provided for @consentSensitiveBody.
  ///
  /// In en, this message translates to:
  /// **'Names of sensitive items are encrypted. Only your phone can read them, not even Fawateer\'s server.'**
  String get consentSensitiveBody;

  /// No description provided for @consentAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart organization'**
  String get consentAiTitle;

  /// No description provided for @consentAiBody.
  ///
  /// In en, this message translates to:
  /// **'AI sorts your spending into categories and finds warranty and return dates. Sensitive items are never sent to the AI.'**
  String get consentAiBody;

  /// No description provided for @consentCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I have read and agree to share my receipts as described above, in line with the Personal Data Protection Law (PDPL).'**
  String get consentCheckbox;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabReceipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get tabReceipts;

  /// No description provided for @tabAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get tabAnalytics;

  /// No description provided for @tabNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get tabNotifications;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get homeGreeting;

  /// No description provided for @homeGreetingName.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeGreetingName(String name);

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No receipts yet'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Pay by card at a partner store and your receipt appears here automatically, or add a paper receipt yourself.'**
  String get homeEmptyBody;

  /// No description provided for @thisMonthSpending.
  ///
  /// In en, this message translates to:
  /// **'Spent this month'**
  String get thisMonthSpending;

  /// No description provided for @moreThanLastMonth.
  ///
  /// In en, this message translates to:
  /// **'{percent} more than last month'**
  String moreThanLastMonth(String percent);

  /// No description provided for @lessThanLastMonth.
  ///
  /// In en, this message translates to:
  /// **'{percent} less than last month'**
  String lessThanLastMonth(String percent);

  /// No description provided for @sameAsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Same as last month'**
  String get sameAsLastMonth;

  /// No description provided for @lastMonthAmount.
  ///
  /// In en, this message translates to:
  /// **'Last month {amount}'**
  String lastMonthAmount(String amount);

  /// No description provided for @addPaperReceipt.
  ///
  /// In en, this message translates to:
  /// **'Add a paper receipt'**
  String get addPaperReceipt;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @byCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get byCategoryTitle;

  /// No description provided for @noSpendingThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No spending this month yet.'**
  String get noSpendingThisMonth;

  /// No description provided for @upcomingDeadlinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming deadlines'**
  String get upcomingDeadlinesTitle;

  /// No description provided for @recentReceiptsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent receipts'**
  String get recentReceiptsTitle;

  /// No description provided for @warranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get warranty;

  /// No description provided for @returnPeriod.
  ///
  /// In en, this message translates to:
  /// **'Return period'**
  String get returnPeriod;

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Ends today} =1{1 day left} other{{count} days left}}'**
  String daysLeft(int count);

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get expired;

  /// No description provided for @endsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String endsOn(String date);

  /// No description provided for @receiptsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your receipts will appear here'**
  String get receiptsEmptyTitle;

  /// No description provided for @receiptsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Organized by month, categorized and easy to search.'**
  String get receiptsEmptyBody;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by store or item'**
  String get searchHint;

  /// No description provided for @filterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterCategory;

  /// No description provided for @filterSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get filterSource;

  /// No description provided for @filterDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get filterDate;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @noMatchingReceipts.
  ///
  /// In en, this message translates to:
  /// **'No receipts match your search.'**
  String get noMatchingReceipts;

  /// No description provided for @sourceZeroTouch.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get sourceZeroTouch;

  /// No description provided for @sourceScanned.
  ///
  /// In en, this message translates to:
  /// **'Scanned'**
  String get sourceScanned;

  /// No description provided for @sourceManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get sourceManual;

  /// No description provided for @receiptDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt details'**
  String get receiptDetailsTitle;

  /// No description provided for @itemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get itemsTitle;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @vat.
  ///
  /// In en, this message translates to:
  /// **'VAT ({rate})'**
  String vat(String rate);

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get chooseCategory;

  /// No description provided for @categoryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Category updated'**
  String get categoryUpdated;

  /// No description provided for @protectedItem.
  ///
  /// In en, this message translates to:
  /// **'Private item'**
  String get protectedItem;

  /// No description provided for @lockedItemHint.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be read on this phone'**
  String get lockedItemHint;

  /// No description provided for @privateProtectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Private purchases protection'**
  String get privateProtectionTitle;

  /// No description provided for @privateProtectionOn.
  ///
  /// In en, this message translates to:
  /// **'On: their names can only be read on your phone'**
  String get privateProtectionOn;

  /// No description provided for @privateProtectionPending.
  ///
  /// In en, this message translates to:
  /// **'Turning on…'**
  String get privateProtectionPending;

  /// No description provided for @protectedItemHint.
  ///
  /// In en, this message translates to:
  /// **'Readable only on your phone'**
  String get protectedItemHint;

  /// No description provided for @openReceipt.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openReceipt;

  /// No description provided for @deadlinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranty & return'**
  String get deadlinesTitle;

  /// No description provided for @moreInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'More information'**
  String get moreInfoTitle;

  /// No description provided for @vatNumber.
  ///
  /// In en, this message translates to:
  /// **'VAT number'**
  String get vatNumber;

  /// No description provided for @invoiceNumber.
  ///
  /// In en, this message translates to:
  /// **'Invoice number'**
  String get invoiceNumber;

  /// No description provided for @branch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get branch;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentMethod;

  /// No description provided for @categoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get categoryFood;

  /// No description provided for @categoryGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get categoryGroceries;

  /// No description provided for @categoryElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get categoryElectronics;

  /// No description provided for @categoryHealthcare.
  ///
  /// In en, this message translates to:
  /// **'Healthcare'**
  String get categoryHealthcare;

  /// No description provided for @categoryClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get categoryClothing;

  /// No description provided for @categoryHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get categoryHome;

  /// No description provided for @categoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get categoryTransport;

  /// No description provided for @categoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get categoryEntertainment;

  /// No description provided for @categoryPersonalCare.
  ///
  /// In en, this message translates to:
  /// **'Personal care'**
  String get categoryPersonalCare;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @categoryUncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get categoryUncategorized;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// No description provided for @period3Months.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get period3Months;

  /// No description provided for @period6Months.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get period6Months;

  /// No description provided for @periodYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get periodYear;

  /// No description provided for @previousPeriod.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousPeriod;

  /// No description provided for @nextPeriod.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextPeriod;

  /// No description provided for @totalSpending.
  ///
  /// In en, this message translates to:
  /// **'Total spending'**
  String get totalSpending;

  /// No description provided for @receiptsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No receipts} =1{1 receipt} other{{count} receipts}}'**
  String receiptsCount(int count);

  /// No description provided for @moreThanPrevious.
  ///
  /// In en, this message translates to:
  /// **'{percent} more than the previous period'**
  String moreThanPrevious(String percent);

  /// No description provided for @lessThanPrevious.
  ///
  /// In en, this message translates to:
  /// **'{percent} less than the previous period'**
  String lessThanPrevious(String percent);

  /// No description provided for @sameAsPrevious.
  ///
  /// In en, this message translates to:
  /// **'Same as the previous period'**
  String get sameAsPrevious;

  /// No description provided for @spendingByCategory.
  ///
  /// In en, this message translates to:
  /// **'Spending by category'**
  String get spendingByCategory;

  /// No description provided for @trendByDay.
  ///
  /// In en, this message translates to:
  /// **'Spending per day'**
  String get trendByDay;

  /// No description provided for @trendLast6Months.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get trendLast6Months;

  /// No description provided for @trendByMonth.
  ///
  /// In en, this message translates to:
  /// **'Spending per month'**
  String get trendByMonth;

  /// No description provided for @topMerchants.
  ///
  /// In en, this message translates to:
  /// **'Top merchants'**
  String get topMerchants;

  /// No description provided for @noSpendingInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No spending in this period.'**
  String get noSpendingInPeriod;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'We will tell you when a new receipt arrives or a deadline is close.'**
  String get notificationsEmptyBody;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @currentLanguageName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get currentLanguageName;

  /// No description provided for @linkedCard.
  ///
  /// In en, this message translates to:
  /// **'Linked card'**
  String get linkedCard;

  /// No description provided for @cardLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked through your bank'**
  String get cardLinked;

  /// No description provided for @cardNotLinked.
  ///
  /// In en, this message translates to:
  /// **'No card linked yet'**
  String get cardNotLinked;

  /// No description provided for @notificationsSection.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsSection;

  /// No description provided for @privacySection.
  ///
  /// In en, this message translates to:
  /// **'Card and privacy'**
  String get privacySection;

  /// No description provided for @settingsSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsSection;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Fawateer · version 1.0 · IMSIU graduation project'**
  String get appVersion;

  /// No description provided for @notifyNewReceipts.
  ///
  /// In en, this message translates to:
  /// **'New receipts'**
  String get notifyNewReceipts;

  /// No description provided for @notifyDeadlines.
  ///
  /// In en, this message translates to:
  /// **'Warranty & return reminders'**
  String get notifyDeadlines;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @addReceipt.
  ///
  /// In en, this message translates to:
  /// **'Add receipt'**
  String get addReceipt;

  /// No description provided for @addReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a receipt'**
  String get addReceiptTitle;

  /// No description provided for @editReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit receipt'**
  String get editReceiptTitle;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @scanCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Have a paper receipt?'**
  String get scanCardTitle;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get choosePhoto;

  /// No description provided for @readingReceipt.
  ///
  /// In en, this message translates to:
  /// **'Reading your receipt…'**
  String get readingReceipt;

  /// No description provided for @readingDone.
  ///
  /// In en, this message translates to:
  /// **'Done! Check the fields below and fix anything that is wrong.'**
  String get readingDone;

  /// No description provided for @receiptInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt details'**
  String get receiptInfoTitle;

  /// No description provided for @merchantNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Store name *'**
  String get merchantNameLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date *'**
  String get dateLabel;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @categoryAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic (the AI chooses)'**
  String get categoryAutomatic;

  /// No description provided for @itemNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Item name *'**
  String get itemNameLabel;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Qty *'**
  String get quantityLabel;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit price *'**
  String get priceLabel;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @removeItem.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get removeItem;

  /// No description provided for @itemsSum.
  ///
  /// In en, this message translates to:
  /// **'Items add up to {amount}'**
  String itemsSum(String amount);

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total paid *'**
  String get totalLabel;

  /// No description provided for @totalHelper.
  ///
  /// In en, this message translates to:
  /// **'Including VAT'**
  String get totalHelper;

  /// No description provided for @requiredHint.
  ///
  /// In en, this message translates to:
  /// **'* Required'**
  String get requiredHint;

  /// No description provided for @returnPolicyLabel.
  ///
  /// In en, this message translates to:
  /// **'Return policy'**
  String get returnPolicyLabel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @receiptSaved.
  ///
  /// In en, this message translates to:
  /// **'Receipt saved'**
  String get receiptSaved;

  /// No description provided for @receiptUpdated.
  ///
  /// In en, this message translates to:
  /// **'Receipt updated'**
  String get receiptUpdated;

  /// No description provided for @receiptPhoto.
  ///
  /// In en, this message translates to:
  /// **'Receipt photo'**
  String get receiptPhoto;

  /// No description provided for @errorAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount, e.g. 12.50'**
  String get errorAmount;

  /// No description provided for @errorQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get errorQuantity;

  /// No description provided for @errorFutureDate.
  ///
  /// In en, this message translates to:
  /// **'The date cannot be in the future'**
  String get errorFutureDate;

  /// No description provided for @errorPhotoNotRead.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t read a receipt in this photo. Try again in better light, or type it below.'**
  String get errorPhotoNotRead;

  /// No description provided for @errorAiBusy.
  ///
  /// In en, this message translates to:
  /// **'The AI service is busy right now. Try again in a minute, or type the receipt below.'**
  String get errorAiBusy;

  /// No description provided for @errorPhotoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The photo is too large (the limit is 10 MB).'**
  String get errorPhotoTooLarge;

  /// No description provided for @errorNotAPhoto.
  ///
  /// In en, this message translates to:
  /// **'Please choose a photo (JPG, PNG or WebP).'**
  String get errorNotAPhoto;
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
