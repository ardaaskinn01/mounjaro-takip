import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/supplement_reminder.dart';
import 'package:mounjaro/data/models/user_profile.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const int _injectionDueId = 101;
  static const int _dayBeforeId = 102;
  static const int _weeklyWeighInId = 103;
  static const int _postInjectionCheckId = 104;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  bool get _isMobilePlatform =>
      !kIsWeb && (Platform.isIOS || Platform.isAndroid);

  Future<void> init() async {
    if (_initialized || !_isMobilePlatform) return;

    try {
      tz_data.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }

      // Başlangıçta izin penceresi açmamak için request* false tutulur;
      // izinler yalnızca kullanıcı kurulumu tamamladığında veya hatırlatıcı açtığında istenir.
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      await _plugin.initialize(
        const InitializationSettings(
          iOS: darwinSettings,
          macOS: darwinSettings,
          android: androidSettings,
        ),
      );
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService.init error: $e');
    }
  }

  Future<bool> requestPermissions() async {
    if (!_isMobilePlatform) return false;
    try {
      await init();
      if (Platform.isIOS) {
        final iosImpl = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        return (await iosImpl?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            )) ??
            false;
      }
      return true;
    } catch (e) {
      debugPrint('NotificationService.requestPermissions error: $e');
      return false;
    }
  }

  NotificationDetails get _details => const NotificationDetails(
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
        android: AndroidNotificationDetails(
          'mounjaro_reminders',
          'Mounjaro Hatırlatıcıları',
          channelDescription:
              'Haftalık enjeksiyon, ön hatırlatma ve kilo/ölçü bildirimleri',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );

  /// Profil ve son enjeksiyona göre tüm hatırlatıcıları yeniden planlar.
  Future<void> rescheduleAll({
    required UserProfile profile,
    required InjectionLog? latestInjection,
  }) async {
    if (!_isMobilePlatform) return;
    try {
      await init();
      if (!_initialized) return;

      await _plugin.cancel(_injectionDueId);
      await _plugin.cancel(_dayBeforeId);
      await _plugin.cancel(_weeklyWeighInId);

      if (!profile.reminderEnabled) return;

      final nextInjection =
          _computeNextInjectionDate(profile, latestInjection);
      final nextSiteLabel = (latestInjection?.site.nextRecommended() ??
              InjectionSite.rightAbdomen)
          .label;
      final doseText =
          formatDoseMg(latestInjection?.doseMg ?? profile.currentDoseMg);

      // 1. Enjeksiyon Günü & Saati Hatırlatıcısı
      await _plugin.zonedSchedule(
        _injectionDueId,
        'Mounjaro Enjeksiyon Zamanı',
        '$doseText dozun için enjeksiyon saati geldi. Önerilen bölge: $nextSiteLabel',
        nextInjection,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: profile.injectionIntervalDays == 7
            ? DateTimeComponents.dayOfWeekAndTime
            : null,
      );

      // 2. 1 Gün Önce Hatırlatıcısı
      if (profile.reminderDayBeforeEnabled) {
        final dayBefore = nextInjection.subtract(const Duration(days: 1));
        if (dayBefore.isAfter(tz.TZDateTime.now(tz.local))) {
          await _plugin.zonedSchedule(
            _dayBeforeId,
            'Yarın Mounjaro Günü',
            'Yarın ${formatTimeHm(profile.preferredInjectionHour, profile.preferredInjectionMinute)} için $doseText enjeksiyonun planlı.',
            dayBefore,
            _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: profile.injectionIntervalDays == 7
                ? DateTimeComponents.dayOfWeekAndTime
                : null,
          );
        }
      }

      // 3. Ek Bildirim: Haftalık Tartım & Ölçü Hatırlatıcısı (tercih edilen gün sabah 09:00)
      final weighInTime = _nextWeekdayAt(
        weekday: profile.preferredInjectionWeekday,
        hour: 9,
        minute: 0,
      );
      await _plugin.zonedSchedule(
        _weeklyWeighInId,
        'Haftalık Kilo & Ölçü Takibi',
        'Sabah güncel kilonu ve bel/basen ölçünü kaydetmeyi unutma.',
        weighInTime,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    } catch (e) {
      debugPrint('NotificationService.rescheduleAll error: $e');
    }
  }

  /// Yeni enjeksiyon girildiğinde 24 saat sonrası için su ve yan etki kontrol bildirimi planlar.
  Future<void> schedulePostInjectionCheck(InjectionLog injection) async {
    if (!_isMobilePlatform) return;
    try {
      await init();
      if (!_initialized) return;
      await _plugin.cancel(_postInjectionCheckId);

      final now = tz.TZDateTime.now(tz.local);
      final checkTime = tz.TZDateTime.from(
        injection.timestamp.add(const Duration(hours: 24)),
        tz.local,
      );

      if (checkTime.isAfter(now)) {
        await _plugin.zonedSchedule(
          _postInjectionCheckId,
          'Enjeksiyon Sonrası Kontrol',
          'Su tüketimini ihmal etme! Bugün kendini nasıl hissediyorsun? Gerekirse yan etki kaydı ekleyebilirsin.',
          checkTime,
          _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    } catch (e) {
      debugPrint('NotificationService.schedulePostInjectionCheck error: $e');
    }
  }

  /// Takviye hatırlatıcılarını seçilen sıklığa göre yeniden planlar.
  Future<void> rescheduleSupplements(
    List<SupplementReminder> supplements,
  ) async {
    if (!_isMobilePlatform) return;
    try {
      await init();
      if (!_initialized) return;

      for (int id = 2000; id < 2080; id++) {
        await _plugin.cancel(id);
      }

      final now = tz.TZDateTime.now(tz.local);
      int nextId = 2000;

      for (final item in supplements) {
        if (!item.enabled) continue;
        if (nextId >= 2075) break;

        var firstFire = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day,
          item.hour,
          item.minute,
        );
        if (!firstFire.isAfter(now)) {
          firstFire = firstFire.add(const Duration(days: 1));
        }

        final title = 'Takviye Zamanı: ${item.name}';
        final body = item.note != null && item.note!.isNotEmpty
            ? item.note!
            : '${item.frequency.label} rutinin için hatırlatma.';

        if (item.frequency == SupplementFrequency.daily) {
          await _plugin.zonedSchedule(
            nextId++,
            title,
            body,
            firstFire,
            _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.time,
          );
        } else if (item.frequency == SupplementFrequency.weekly) {
          await _plugin.zonedSchedule(
            nextId++,
            title,
            body,
            firstFire,
            _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          );
        } else {
          // 2 günde bir, 3 günde bir veya haftada 2 kez için sıradaki 4 döngüyü planla.
          for (int k = 0; k < 4 && nextId < 2075; k++) {
            final scheduled = firstFire.add(
              Duration(days: k * item.frequency.intervalDays),
            );
            await _plugin.zonedSchedule(
              nextId++,
              title,
              body,
              scheduled,
              _details,
              androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
              uiLocalNotificationDateInterpretation:
                  UILocalNotificationDateInterpretation.absoluteTime,
            );
          }
        }
      }
    } catch (e) {
      debugPrint('NotificationService.rescheduleSupplements error: $e');
    }
  }

  tz.TZDateTime _computeNextInjectionDate(
    UserProfile profile,
    InjectionLog? latestInjection,
  ) {
    final now = tz.TZDateTime.now(tz.local);
    if (latestInjection != null) {
      var candidate = tz.TZDateTime.from(
        latestInjection.timestamp.add(
          Duration(days: profile.injectionIntervalDays),
        ),
        tz.local,
      );
      while (!candidate.isAfter(now)) {
        candidate = candidate.add(Duration(days: profile.injectionIntervalDays));
      }
      return candidate;
    }

    return _nextWeekdayAt(
      weekday: profile.preferredInjectionWeekday,
      hour: profile.preferredInjectionHour,
      minute: profile.preferredInjectionMinute,
    );
  }

  tz.TZDateTime _nextWeekdayAt({
    required int weekday,
    required int hour,
    required int minute,
  }) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    var daysAhead = (weekday - scheduled.weekday) % 7;
    if (daysAhead < 0) daysAhead += 7;
    scheduled = scheduled.add(Duration(days: daysAhead));
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 7));
    }
    return scheduled;
  }
}
