import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_uz.dart';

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
  static const List<Locale> supportedLocales = <Locale>[Locale('uz')];

  /// No description provided for @appTitle.
  ///
  /// In uz, this message translates to:
  /// **'Sarthros'**
  String get appTitle;

  /// No description provided for @phoneEntryTitle.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqamingiz'**
  String get phoneEntryTitle;

  /// No description provided for @phoneEntryHint.
  ///
  /// In uz, this message translates to:
  /// **'+998 90 123 45 67'**
  String get phoneEntryHint;

  /// No description provided for @phoneEntrySendCode.
  ///
  /// In uz, this message translates to:
  /// **'Kod yuborish'**
  String get phoneEntrySendCode;

  /// No description provided for @otpTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlash kodi'**
  String get otpTitle;

  /// No description provided for @otpHint.
  ///
  /// In uz, this message translates to:
  /// **'SMS orqali kelgan kodni kiriting'**
  String get otpHint;

  /// No description provided for @otpVerify.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlash'**
  String get otpVerify;

  /// No description provided for @otpResend.
  ///
  /// In uz, this message translates to:
  /// **'Kodni qayta yuborish'**
  String get otpResend;

  /// No description provided for @nameEntryTitle.
  ///
  /// In uz, this message translates to:
  /// **'Ismingiz'**
  String get nameEntryTitle;

  /// No description provided for @nameEntryHint.
  ///
  /// In uz, this message translates to:
  /// **'Ismingizni kiriting'**
  String get nameEntryHint;

  /// No description provided for @nameEntryContinue.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish'**
  String get nameEntryContinue;

  /// No description provided for @homeUpcomingTitle.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi tashrifingiz'**
  String get homeUpcomingTitle;

  /// No description provided for @homeNoUpcoming.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha rejalashtirilgan tashrifingiz yoʻq'**
  String get homeNoUpcoming;

  /// No description provided for @homeBookButton.
  ///
  /// In uz, this message translates to:
  /// **'Tashrif band qilish'**
  String get homeBookButton;

  /// No description provided for @homeLoyaltyProgress.
  ///
  /// In uz, this message translates to:
  /// **'{visits}/{target} tashrif — keyingi tashrifda chegirma!'**
  String homeLoyaltyProgress(int visits, int target);

  /// No description provided for @myBookingsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mening tashriflarim'**
  String get myBookingsTitle;

  /// No description provided for @myBookingsUpcomingTab.
  ///
  /// In uz, this message translates to:
  /// **'Rejalashtirilgan'**
  String get myBookingsUpcomingTab;

  /// No description provided for @myBookingsHistoryTab.
  ///
  /// In uz, this message translates to:
  /// **'Tarix'**
  String get myBookingsHistoryTab;

  /// No description provided for @myBookingsEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Bu yerda hech narsa yoʻq'**
  String get myBookingsEmpty;

  /// No description provided for @cancelButton.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get cancelButton;

  /// No description provided for @rescheduleButton.
  ///
  /// In uz, this message translates to:
  /// **'Koʻchirish'**
  String get rescheduleButton;

  /// No description provided for @cancelConfirmTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tashrifni bekor qilasizmi?'**
  String get cancelConfirmTitle;

  /// No description provided for @cancelConfirmBody.
  ///
  /// In uz, this message translates to:
  /// **'Bu amalni qaytarib bo\'lmaydi.'**
  String get cancelConfirmBody;

  /// No description provided for @confirmYes.
  ///
  /// In uz, this message translates to:
  /// **'Ha'**
  String get confirmYes;

  /// No description provided for @confirmNo.
  ///
  /// In uz, this message translates to:
  /// **'Yo\'q'**
  String get confirmNo;

  /// No description provided for @statusUpcoming.
  ///
  /// In uz, this message translates to:
  /// **'Rejalashtirilgan'**
  String get statusUpcoming;

  /// No description provided for @statusCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilingan'**
  String get statusCancelled;

  /// No description provided for @statusCompleted.
  ///
  /// In uz, this message translates to:
  /// **'Bajarildi'**
  String get statusCompleted;

  /// No description provided for @statusNoShow.
  ///
  /// In uz, this message translates to:
  /// **'Kelmadi'**
  String get statusNoShow;

  /// No description provided for @bookingTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tashrif band qilish'**
  String get bookingTitle;

  /// No description provided for @bookingSelectService.
  ///
  /// In uz, this message translates to:
  /// **'Xizmatni tanlang'**
  String get bookingSelectService;

  /// No description provided for @bookingSelectDate.
  ///
  /// In uz, this message translates to:
  /// **'Sanani tanlang'**
  String get bookingSelectDate;

  /// No description provided for @bookingSelectTime.
  ///
  /// In uz, this message translates to:
  /// **'Vaqtni tanlang'**
  String get bookingSelectTime;

  /// No description provided for @bookingNoSlots.
  ///
  /// In uz, this message translates to:
  /// **'Bu sana uchun bo\'sh vaqt yoʻq'**
  String get bookingNoSlots;

  /// No description provided for @bookingConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlash'**
  String get bookingConfirm;

  /// No description provided for @bookingSuccess.
  ///
  /// In uz, this message translates to:
  /// **'Tashrifingiz tasdiqlandi!'**
  String get bookingSuccess;

  /// No description provided for @barberDashboardTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bugungi tashriflar'**
  String get barberDashboardTitle;

  /// No description provided for @barberMarkCompleted.
  ///
  /// In uz, this message translates to:
  /// **'Bajarildi'**
  String get barberMarkCompleted;

  /// No description provided for @barberMarkNoShow.
  ///
  /// In uz, this message translates to:
  /// **'Kelmadi'**
  String get barberMarkNoShow;

  /// No description provided for @barberClientsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mijozlar'**
  String get barberClientsTitle;

  /// No description provided for @barberClientVisits.
  ///
  /// In uz, this message translates to:
  /// **'{count} tashrif'**
  String barberClientVisits(int count);

  /// No description provided for @barberClientNoShows.
  ///
  /// In uz, this message translates to:
  /// **'{count} marta kelmagan'**
  String barberClientNoShows(int count);

  /// No description provided for @barberScheduleTitle.
  ///
  /// In uz, this message translates to:
  /// **'Ish vaqti'**
  String get barberScheduleTitle;

  /// No description provided for @barberServicesTitle.
  ///
  /// In uz, this message translates to:
  /// **'Xizmatlar'**
  String get barberServicesTitle;

  /// No description provided for @barberAddService.
  ///
  /// In uz, this message translates to:
  /// **'Xizmat qo\'shish'**
  String get barberAddService;

  /// No description provided for @serviceNameLabel.
  ///
  /// In uz, this message translates to:
  /// **'Xizmat nomi'**
  String get serviceNameLabel;

  /// No description provided for @serviceDurationLabel.
  ///
  /// In uz, this message translates to:
  /// **'Davomiyligi (daqiqa)'**
  String get serviceDurationLabel;

  /// No description provided for @servicePriceLabel.
  ///
  /// In uz, this message translates to:
  /// **'Narxi (ixtiyoriy)'**
  String get servicePriceLabel;

  /// No description provided for @barberLoyaltySettingsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Sodiqlik dasturi'**
  String get barberLoyaltySettingsTitle;

  /// No description provided for @barberLoyaltyEveryN.
  ///
  /// In uz, this message translates to:
  /// **'Har nechinchi tashrifda chegirma'**
  String get barberLoyaltyEveryN;

  /// No description provided for @barberAddPhotos.
  ///
  /// In uz, this message translates to:
  /// **'Rasm qo\'shish'**
  String get barberAddPhotos;

  /// No description provided for @photoBefore.
  ///
  /// In uz, this message translates to:
  /// **'Oldin'**
  String get photoBefore;

  /// No description provided for @photoAfter.
  ///
  /// In uz, this message translates to:
  /// **'Keyin'**
  String get photoAfter;

  /// No description provided for @saveButton.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get saveButton;

  /// No description provided for @loading.
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmoqda...'**
  String get loading;

  /// No description provided for @errorGeneric.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik yuz berdi. Qayta urinib ko\'ring.'**
  String get errorGeneric;

  /// No description provided for @navHome.
  ///
  /// In uz, this message translates to:
  /// **'Bosh sahifa'**
  String get navHome;

  /// No description provided for @navBookings.
  ///
  /// In uz, this message translates to:
  /// **'Tashriflarim'**
  String get navBookings;

  /// No description provided for @navDashboard.
  ///
  /// In uz, this message translates to:
  /// **'Tashriflar'**
  String get navDashboard;

  /// No description provided for @navClients.
  ///
  /// In uz, this message translates to:
  /// **'Mijozlar'**
  String get navClients;

  /// No description provided for @navServices.
  ///
  /// In uz, this message translates to:
  /// **'Xizmatlar'**
  String get navServices;

  /// No description provided for @navSettings.
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalar'**
  String get navSettings;

  /// No description provided for @weekdayMon.
  ///
  /// In uz, this message translates to:
  /// **'Dushanba'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In uz, this message translates to:
  /// **'Seshanba'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In uz, this message translates to:
  /// **'Chorshanba'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In uz, this message translates to:
  /// **'Payshanba'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In uz, this message translates to:
  /// **'Juma'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In uz, this message translates to:
  /// **'Shanba'**
  String get weekdaySat;

  /// No description provided for @weekdaySun.
  ///
  /// In uz, this message translates to:
  /// **'Yakshanba'**
  String get weekdaySun;

  /// No description provided for @barberAddTimeRange.
  ///
  /// In uz, this message translates to:
  /// **'Vaqt oralig\'ini qo\'shish'**
  String get barberAddTimeRange;

  /// No description provided for @barberBlockedSlotsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yopiq kunlar'**
  String get barberBlockedSlotsTitle;

  /// No description provided for @barberAddBlockedDate.
  ///
  /// In uz, this message translates to:
  /// **'Sana yopish'**
  String get barberAddBlockedDate;

  /// No description provided for @blockReasonLabel.
  ///
  /// In uz, this message translates to:
  /// **'Sabab (ixtiyoriy)'**
  String get blockReasonLabel;

  /// No description provided for @appointmentDetailTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tashrif tafsilotlari'**
  String get appointmentDetailTitle;

  /// No description provided for @appointmentClientLabel.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz'**
  String get appointmentClientLabel;

  /// No description provided for @appointmentServiceLabel.
  ///
  /// In uz, this message translates to:
  /// **'Xizmat'**
  String get appointmentServiceLabel;

  /// No description provided for @appointmentDateTimeLabel.
  ///
  /// In uz, this message translates to:
  /// **'Sana va vaqt'**
  String get appointmentDateTimeLabel;

  /// No description provided for @pickPhotoButton.
  ///
  /// In uz, this message translates to:
  /// **'Rasm tanlash'**
  String get pickPhotoButton;

  /// No description provided for @rescheduleTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tashrifni ko\'chirish'**
  String get rescheduleTitle;

  /// No description provided for @noServicesYet.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha xizmatlar yo\'q'**
  String get noServicesYet;

  /// No description provided for @addButton.
  ///
  /// In uz, this message translates to:
  /// **'Qo\'shish'**
  String get addButton;

  /// No description provided for @editButton.
  ///
  /// In uz, this message translates to:
  /// **'Tahrirlash'**
  String get editButton;

  /// No description provided for @deleteButton.
  ///
  /// In uz, this message translates to:
  /// **'O\'chirish'**
  String get deleteButton;

  /// No description provided for @confirmDeleteService.
  ///
  /// In uz, this message translates to:
  /// **'Xizmatni o\'chirishni tasdiqlaysizmi?'**
  String get confirmDeleteService;

  /// No description provided for @noClientsYet.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha mijozlar yo\'q'**
  String get noClientsYet;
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
      <String>['uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
