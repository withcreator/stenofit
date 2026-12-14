import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'cloud.dart';

import 'package:stenofit/domain/models/identity.dart';

// ignore_for_file: constant_identifier_names
enum Event {
  onboarding_started,
  onboarding_completed,
  anatomy_opened,
  muscle_selected,
  exercise_viewed,
  workout_started,
  workout_completed,
  first_record,
  equipment_profile_created,
  paywall_viewed,
  trial_started,
  subscription_purchased,
  purchase_restored,
}

void event(Event name) {
  if (tracking) {
    unawaited(
      FirebaseAnalytics.instance.logEvent(name: name.name).catchError((
        Object error,
      ) {
        debugPrint('Analytics unavailable');
      }),
    );
  }
}

final alerts = FlutterLocalNotificationsPlugin();
bool ready = false;
Future<void> setupAlerts() async {
  if (ready) return;
  tz.initializeTimeZones();
  tz.setLocalLocation(
    tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier),
  );
  await alerts.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_stat'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
  );
  ready = true;
}

Future<void> reminder(
  int id,
  bool enable, {
  int hour = 18,
  int minute = 0,
  int day = 1,
}) async {
  await setupAlerts();
  await alerts.cancel(id: id);
  if (!enable) return;
  final granted =
      await alerts
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, sound: true) ??
      await alerts
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission() ??
      false;
  if (!granted) throw StateError('Notifications disabled');
  if (id == 1) return;
  final time = tz.TZDateTime.now(tz.local);
  var next = tz.TZDateTime(
    tz.local,
    time.year,
    time.month,
    time.day,
    hour,
    minute,
  );
  while (next.weekday != day || !next.isAfter(time)) {
    next = tz.TZDateTime(
      tz.local,
      next.year,
      next.month,
      next.day + 1,
      hour,
      minute,
    );
  }
  await schedule(
    id,
    next,
    id == 2
        ? 'Ready for your planned workout?'
        : 'A new week. Choose your training goal.',
  );
}

Future<void> schedule(int id, tz.TZDateTime when, String message) =>
    alerts.zonedSchedule(
      id: id,
      title: productName,
      body: message,
      scheduledDate: when,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'training',
          'Training reminders',
          importance: Importance.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: id == 1
          ? null
          : DateTimeComponents.dayOfWeekAndTime,
    );
Future<void> scheduleRest() async {
  try {
    await setupAlerts();
    await schedule(
      1,
      tz.TZDateTime.now(tz.local).add(const Duration(seconds: 90)),
      'Rest timer finished. Continue when ready.',
    );
  } catch (_) {
    debugPrint('Rest alert unavailable');
  }
}

Future<void> cancelRest() async {
  if (ready) await alerts.cancel(id: 1);
}
