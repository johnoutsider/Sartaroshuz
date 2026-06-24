// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appTitle => 'Sarthros';

  @override
  String get phoneEntryTitle => 'Telefon raqamingiz';

  @override
  String get phoneEntryHint => '+998 90 123 45 67';

  @override
  String get phoneEntrySendCode => 'Kod yuborish';

  @override
  String get otpTitle => 'Tasdiqlash kodi';

  @override
  String get otpHint => 'SMS orqali kelgan kodni kiriting';

  @override
  String get otpVerify => 'Tasdiqlash';

  @override
  String get otpResend => 'Kodni qayta yuborish';

  @override
  String get nameEntryTitle => 'Ismingiz';

  @override
  String get nameEntryHint => 'Ismingizni kiriting';

  @override
  String get nameEntryContinue => 'Davom etish';

  @override
  String get homeUpcomingTitle => 'Keyingi tashrifingiz';

  @override
  String get homeNoUpcoming => 'Hozircha rejalashtirilgan tashrifingiz yoʻq';

  @override
  String get homeBookButton => 'Tashrif band qilish';

  @override
  String homeLoyaltyProgress(int visits, int target) {
    return '$visits/$target tashrif — keyingi tashrifda chegirma!';
  }

  @override
  String get myBookingsTitle => 'Mening tashriflarim';

  @override
  String get myBookingsUpcomingTab => 'Rejalashtirilgan';

  @override
  String get myBookingsHistoryTab => 'Tarix';

  @override
  String get myBookingsEmpty => 'Bu yerda hech narsa yoʻq';

  @override
  String get cancelButton => 'Bekor qilish';

  @override
  String get rescheduleButton => 'Koʻchirish';

  @override
  String get cancelConfirmTitle => 'Tashrifni bekor qilasizmi?';

  @override
  String get cancelConfirmBody => 'Bu amalni qaytarib bo\'lmaydi.';

  @override
  String get confirmYes => 'Ha';

  @override
  String get confirmNo => 'Yo\'q';

  @override
  String get statusUpcoming => 'Rejalashtirilgan';

  @override
  String get statusCancelled => 'Bekor qilingan';

  @override
  String get statusCompleted => 'Bajarildi';

  @override
  String get statusNoShow => 'Kelmadi';

  @override
  String get bookingTitle => 'Tashrif band qilish';

  @override
  String get bookingSelectService => 'Xizmatni tanlang';

  @override
  String get bookingSelectDate => 'Sanani tanlang';

  @override
  String get bookingSelectTime => 'Vaqtni tanlang';

  @override
  String get bookingNoSlots => 'Bu sana uchun bo\'sh vaqt yoʻq';

  @override
  String get bookingConfirm => 'Tasdiqlash';

  @override
  String get bookingSuccess => 'Tashrifingiz tasdiqlandi!';

  @override
  String get barberDashboardTitle => 'Bugungi tashriflar';

  @override
  String get barberMarkCompleted => 'Bajarildi';

  @override
  String get barberMarkNoShow => 'Kelmadi';

  @override
  String get barberClientsTitle => 'Mijozlar';

  @override
  String barberClientVisits(int count) {
    return '$count tashrif';
  }

  @override
  String barberClientNoShows(int count) {
    return '$count marta kelmagan';
  }

  @override
  String get barberScheduleTitle => 'Ish vaqti';

  @override
  String get barberServicesTitle => 'Xizmatlar';

  @override
  String get barberAddService => 'Xizmat qo\'shish';

  @override
  String get serviceNameLabel => 'Xizmat nomi';

  @override
  String get serviceDurationLabel => 'Davomiyligi (daqiqa)';

  @override
  String get servicePriceLabel => 'Narxi (ixtiyoriy)';

  @override
  String get barberLoyaltySettingsTitle => 'Sodiqlik dasturi';

  @override
  String get barberLoyaltyEveryN => 'Har nechinchi tashrifda chegirma';

  @override
  String get barberAddPhotos => 'Rasm qo\'shish';

  @override
  String get photoBefore => 'Oldin';

  @override
  String get photoAfter => 'Keyin';

  @override
  String get saveButton => 'Saqlash';

  @override
  String get loading => 'Yuklanmoqda...';

  @override
  String get errorGeneric => 'Xatolik yuz berdi. Qayta urinib ko\'ring.';

  @override
  String get navHome => 'Bosh sahifa';

  @override
  String get navBookings => 'Tashriflarim';

  @override
  String get navDashboard => 'Tashriflar';

  @override
  String get navClients => 'Mijozlar';

  @override
  String get navServices => 'Xizmatlar';

  @override
  String get navSettings => 'Sozlamalar';

  @override
  String get weekdayMon => 'Dushanba';

  @override
  String get weekdayTue => 'Seshanba';

  @override
  String get weekdayWed => 'Chorshanba';

  @override
  String get weekdayThu => 'Payshanba';

  @override
  String get weekdayFri => 'Juma';

  @override
  String get weekdaySat => 'Shanba';

  @override
  String get weekdaySun => 'Yakshanba';

  @override
  String get barberAddTimeRange => 'Vaqt oralig\'ini qo\'shish';

  @override
  String get barberBlockedSlotsTitle => 'Yopiq kunlar';

  @override
  String get barberAddBlockedDate => 'Sana yopish';

  @override
  String get blockReasonLabel => 'Sabab (ixtiyoriy)';

  @override
  String get appointmentDetailTitle => 'Tashrif tafsilotlari';

  @override
  String get appointmentClientLabel => 'Mijoz';

  @override
  String get appointmentServiceLabel => 'Xizmat';

  @override
  String get appointmentDateTimeLabel => 'Sana va vaqt';

  @override
  String get pickPhotoButton => 'Rasm tanlash';

  @override
  String get rescheduleTitle => 'Tashrifni ko\'chirish';

  @override
  String get noServicesYet => 'Hozircha xizmatlar yo\'q';

  @override
  String get addButton => 'Qo\'shish';

  @override
  String get editButton => 'Tahrirlash';

  @override
  String get deleteButton => 'O\'chirish';

  @override
  String get confirmDeleteService => 'Xizmatni o\'chirishni tasdiqlaysizmi?';

  @override
  String get noClientsYet => 'Hozircha mijozlar yo\'q';
}
