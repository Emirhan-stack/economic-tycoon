import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

enum NotificationSoundOption {
  vaultChime(
    'vault_chime',
    'Kasa Çanı',
    'sfx_vault_chime',
    'sfx_vault_chime.wav',
    'tycoon_channel_vault',
    'Kasa & Gelir Bildirimleri',
  ),
  vipBell(
    'vip_bell',
    'VIP Zil',
    'sfx_vip_bell',
    'sfx_vip_bell.wav',
    'tycoon_channel_vip',
    'VIP & Holding Bildirimleri',
  ),
  systemDefault(
    'system_default',
    'Sistem',
    null,
    null,
    'tycoon_channel_system',
    'Varsayılan Sistem Bildirimleri',
  );

  final String rawValue;
  final String label;
  final String? androidRawName;
  final String? iosSoundFilename;
  final String androidChannelId;
  final String androidChannelName;

  const NotificationSoundOption(
    this.rawValue,
    this.label,
    this.androidRawName,
    this.iosSoundFilename,
    this.androidChannelId,
    this.androidChannelName,
  );

  static NotificationSoundOption fromRaw(String? raw) {
    for (final opt in NotificationSoundOption.values) {
      if (opt.rawValue == raw) return opt;
    }
    return NotificationSoundOption.vaultChime;
  }
}

/// Cross-platform (Android + iOS) local notification scheduler with selectable custom sounds.
/// Safely no-ops in tests, web, or desktop hosts without native notification bindings.
class NotificationService {
  static const int idUpgradeComplete = 101;
  static const int idShowroomLicenseComplete = 105;
  static const int idRestorationComplete = 102;
  static const int idOfflineVaultFull = 103;
  static const int idDailyStreakReminder = 104;
  static const int idTestNotification = 999;

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static bool _initializing = false;

  static bool get _isSupportedMobilePlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static Future<void> init() async {
    if (!_isSupportedMobilePlatform || _initialized || _initializing) return;
    _initializing = true;
    try {
      tz.initializeTimeZones();

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );

      await _plugin.initialize(settings);

      if (Platform.isAndroid) {
        final androidImpl = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        if (androidImpl != null) {
          for (final opt in NotificationSoundOption.values) {
            await androidImpl.createNotificationChannel(
              AndroidNotificationChannel(
                opt.androidChannelId,
                opt.androidChannelName,
                description:
                    'Economic Tycoon oyun bildirimleri (${opt.label})',
                importance: Importance.high,
                sound: opt.androidRawName != null
                    ? RawResourceAndroidNotificationSound(opt.androidRawName!)
                    : null,
                playSound: true,
              ),
            );
          }
        }
      }
      _initialized = true;
    } catch (_) {
      // Safe no-op in headless/test environments
    } finally {
      _initializing = false;
    }
  }

  static Future<bool> requestPermissions() async {
    if (!_isSupportedMobilePlatform) return false;
    await init();
    if (!_initialized) return false;
    try {
      if (Platform.isAndroid) {
        final androidImpl = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        return await androidImpl?.requestNotificationsPermission() ?? true;
      }
      if (Platform.isIOS) {
        final iosImpl = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        return await iosImpl?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
    } catch (_) {}
    return false;
  }

  static NotificationDetails _detailsFor(NotificationSoundOption sound) {
    final androidDetails = AndroidNotificationDetails(
      sound.androidChannelId,
      sound.androidChannelName,
      channelDescription: 'Economic Tycoon oyun bildirimleri (${sound.label})',
      importance: Importance.high,
      priority: Priority.high,
      sound: sound.androidRawName != null
          ? RawResourceAndroidNotificationSound(sound.androidRawName!)
          : null,
      playSound: true,
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: sound.iosSoundFilename,
    );

    return NotificationDetails(android: androidDetails, iOS: iosDetails);
  }

  static Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required Duration delay,
    required bool enabled,
    required NotificationSoundOption sound,
  }) async {
    if (!_isSupportedMobilePlatform) return;
    await init();
    if (!_initialized) return;
    try {
      await _plugin.cancel(id);
      if (!enabled || delay <= const Duration(seconds: 2)) return;

      final scheduled = tz.TZDateTime.now(tz.UTC).add(delay);
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduled,
        _detailsFor(sound),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {}
  }

  static Future<void> showTest({
    required NotificationSoundOption sound,
  }) async {
    if (!_isSupportedMobilePlatform) return;
    await init();
    if (!_initialized) return;
    try {
      await requestPermissions();
      await _plugin.show(
        idTestNotification,
        'Economic Tycoon • Test Bildirimi',
        'Aktif bildirim sesi: ${sound.label}',
        _detailsFor(sound),
      );
    } catch (_) {}
  }

  static Future<void> cancel(int id) async {
    if (!_isSupportedMobilePlatform || !_initialized) return;
    try {
      await _plugin.cancel(id);
    } catch (_) {}
  }

  static Future<void> cancelAll() async {
    if (!_isSupportedMobilePlatform || !_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
