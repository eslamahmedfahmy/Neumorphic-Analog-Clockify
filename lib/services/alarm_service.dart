import 'dart:math';
import 'package:alarm/alarm.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:clock_analog/view_model/bloc/alarm_bloc/alarm_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/alarm_model.dart';

class MyAlarm {
  /// Asks for the Android 13+ notification permission and the Android 12+
  /// exact-alarm permission. Returns false if the alarm can not ring reliably.
  /// Other platforms need no runtime request here.
  static Future<bool> ensurePermissions() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return true;
    final notification = await Permission.notification.request();
    final exact = await Permission.scheduleExactAlarm.request();
    return notification.isGranted && exact.isGranted;
  }

  static final Random _random = Random();

  /// A positive 31-bit id. The old range (0 to 99) made collisions likely,
  /// and a collision silently replaces an existing alarm.
  static int _newAlarmId() => _random.nextInt(0x7fffffff);

  static Future<void> setAlarm(TimeOfDay time, BuildContext context) async {
    if (!await ensurePermissions()) return;
    if (!context.mounted) return;
    // Read the cubit before the async gap so no BuildContext is used after it.
    final cubit = BlocProvider.of<AlarmCubit>(context);
    final timeOfDay = time;
    final now = DateTime.now();
    var dateTime = DateTime(
        now.year, now.month, now.day, timeOfDay.hour, timeOfDay.minute);
    if (dateTime.isBefore(now)) {
      // The chosen time already passed today: ring tomorrow at that time.
      dateTime = dateTime.add(const Duration(days: 1));
    }
    final alarmSettings = AlarmSettings(
      id: _newAlarmId(),
      dateTime: dateTime,
      assetAudioPath: 'assets/audio/tune.mp3',
      loopAudio: true,
      vibrate: true,
      warningNotificationOnKill: true,
      volumeSettings: VolumeSettings.fade(
        volume: 1.0,
        fadeDuration: const Duration(seconds: 3),
      ),
      notificationSettings: const NotificationSettings(
        title: 'Alarm is Playing',
        body: 'Tap to stop',
        stopButton: 'Stop',
      ),
    );

    final day = DateUtils.isSameDay(dateTime, now) ? 'Today' : 'Tomorrow';
    final label = '${timeOfDay.hourOfPeriod}:'
        '${timeOfDay.minute.toString().padLeft(2, '0')} '
        '${timeOfDay.period.name}';

    Alarm.set(alarmSettings: alarmSettings).then((value) {
      cubit.helper.insert(AlarmModel(
          key: DateTime.now().microsecondsSinceEpoch.toString(),
          hour: time.hourOfPeriod.toString(),
          period: time.period.name,
          min: time.minute.toString(),
          day: day,
          isEnabled: 'true',
          alarmId: alarmSettings.id.toString(),
          title: label));
    }).then((value) {
      cubit.getData();
    });
  }
}
