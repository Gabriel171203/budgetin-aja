import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/utils/format.dart';

/// Pengingat lokal (PRD §33) — tanpa server.
///
/// - Daily reminder: "Jangan lupa mencatat pengeluaran hari ini."
/// - Recurring payment reminder dipicu dari dalam aplikasi.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;
  bool get isReady => _ready;

  static const int _dailyReminderId = 1001;
  static const int _budgetWarningId = 1002;
  static const int _recurringId = 1003;
  static const int _accountWarningBaseId = 2000;

  static const String _channelIdReminder = 'daily_reminder';
  static const String _channelIdWarning = 'budget_warning';
  static const String _channelIdAccountWarning = 'account_warning';

  Future<void> init() async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    String tzName = 'Asia/Jakarta';
    try {
      tzName = (await FlutterTimezone.getLocalTimezone()).identifier;
    } catch (_) {
      // Perangkat tanpa plugin timezone → fallback WIB.
    }
    try {
      tz.setLocalLocation(tz.getLocation(tzName));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    }

    const AndroidInitializationSettings android =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings =
        InitializationSettings(android: android);

    await _plugin.initialize(settings);
    await _createChannels();
    _ready = true;
  }

  Future<void> _createChannels() async {
    const AndroidNotificationChannel reminder = AndroidNotificationChannel(
      _channelIdReminder,
      'Pengingat harian',
      description: 'Pengingat untuk mencatat pengeluaran setiap hari',
      importance: Importance.defaultImportance,
    );
    const AndroidNotificationChannel warning = AndroidNotificationChannel(
      _channelIdWarning,
      'Peringatan budget',
      description: 'Peringatan saat budget kategori mendekati batas',
      importance: Importance.high,
    );
    const AndroidNotificationChannel accountWarning =
        AndroidNotificationChannel(
      _channelIdAccountWarning,
      'Peringatan saldo akun',
      description:
          'Peringatan saat saldo akun tunai, bank, atau e-wallet habis atau minus',
      importance: Importance.high,
    );
    final AndroidFlutterLocalNotificationsPlugin? android =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(reminder);
    await android?.createNotificationChannel(warning);
    await android?.createNotificationChannel(accountWarning);
  }

  /// Izin notifikasi Android 13+.
  Future<void> requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? android =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
  }

  /// Jadwalkan pengingat harian pukul 20.00 (PRD §33).
  Future<void> scheduleDailyReminder() async {
    if (!_ready) return;
    await cancelDailyReminder();
    try {
      await _plugin.zonedSchedule(
        _dailyReminderId,
        'Jangan lupa catat 📝',
        'Ambil 10 detik untuk mencatat pengeluaran hari ini supaya forecast '
        'dan budgetmu tetap akurat.',
        _nextInstanceOf(20, 0),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelIdReminder,
            'Pengingat harian',
            channelDescription:
                'Pengingat untuk mencatat pengeluaran setiap hari',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {
      // Perangkat tanpa izin / emulator tertentu — fitur tidak wajib gagal.
    }
  }

  Future<void> cancelDailyReminder() async {
    if (!_ready) return;
    await _plugin.cancel(_dailyReminderId);
  }

  /// Peringatan budget yang dipicu saat dashboard dimuat.
  Future<void> showBudgetWarning(String category, int percent) async {
    if (!_ready) return;
    try {
      await _plugin.show(
        _budgetWarningId,
        'Budget $category $percent%',
        'Budget $category sudah terpakai $percent%. Sisanya mungkin perlu '
        'ditekan supaya aman sampai akhir bulan.',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelIdWarning,
            'Peringatan budget',
            channelDescription: 'Peringatan saat budget mendekati batas',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
    } catch (_) {}
  }

  /// Peringatan saldo akun habis atau minus (PRD §20).
  Future<void> showAccountWarning(String accountName, int balance,
      {int accountId = 0}) async {
    if (!_ready) return;
    try {
      final bool isNegative = balance < 0;
      final String title = isNegative
          ? 'Saldo $accountName minus ⚠️'
          : 'Saldo $accountName habis ⚠️';
      final String body = isNegative
          ? 'Saldo $accountName saat ini ${Format.rupiah(balance)}. Pengeluaran melebihi saldo akun.'
          : 'Saldo $accountName sudah Rp0. Isi ulang sebelum bertransaksi kembali.';

      await _plugin.show(
        _accountWarningBaseId + (accountId.abs() % 500),
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelIdAccountWarning,
            'Peringatan saldo akun',
            channelDescription:
                'Peringatan saat saldo akun tunai, bank, atau e-wallet habis atau minus',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
    } catch (_) {}
  }

  /// Pengingat pembayaran rutin (PRD §29/§33).
  Future<void> showRecurringReminder(String title, String body) async {
    if (!_ready) return;
    try {
      await _plugin.show(
        _recurringId,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelIdReminder,
            'Pengingat harian',
            channelDescription: 'Pengingat pembayaran rutin',
            importance: Importance.defaultImportance,
          ),
        ),
      );
    } catch (_) {}
  }

  tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
