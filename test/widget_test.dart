import 'package:clock_analog/model/alarm_model.dart';
import 'package:clock_analog/view/common_widget/soft_button.dart';
import 'package:clock_analog/view/splash_view/splash_screen.dart';
import 'package:clock_analog/view_model/bloc/stopwatch_bloc/stopwatch_cubit.dart';
import 'package:clock_analog/view_model/bloc/stopwatch_bloc/stopwatch_states.dart';
import 'package:clock_analog/view_model/bloc/time_bloc/time_bloc.dart';
import 'package:clock_analog/view_model/bloc/time_bloc/time_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StopwatchCubit', () {
    testWidgets('counts seconds with two digits and stops at zero',
        (tester) async {
      final cubit = StopwatchCubit();
      expect(cubit.state, isA<StopSate>());

      cubit.startTimer();
      await tester.pump(const Duration(seconds: 5));
      final running = cubit.state as StartSate;
      expect(running.sec, '05');
      expect(running.min, '00');

      cubit.pauseTimer();
      expect(cubit.state, isA<PauseSate>());
      await tester.pump(const Duration(seconds: 3));
      expect(cubit.sec, 5, reason: 'paused time must not move');

      cubit.stopTimer();
      expect(cubit.state, isA<StopSate>());
      await cubit.close();
    });

    test('stopTimer before start does not throw', () async {
      final cubit = StopwatchCubit();
      cubit.stopTimer();
      expect(cubit.state, isA<StopSate>());
      await cubit.close();
    });
  });

  test('TimeCubit starts with the current time', () async {
    final cubit = TimeCubit();
    expect(cubit.state, isA<UpdateTime>());
    await cubit.close();
  });

  test('AlarmModel survives a map round trip', () {
    final model = AlarmModel(
      key: 'k1',
      hour: '7',
      period: 'am',
      min: '30',
      day: 'Today',
      isEnabled: 'true',
      alarmId: '42',
      title: 'Alarm N',
    );
    final copy = AlarmModel.fromMap(model.toMap());
    expect(copy.toMap(), model.toMap());
  });

  testWidgets('splash screen shows the logo button and can be disposed early',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    expect(find.byType(CircularSoftButton), findsOneWidget);
    // Leaving before the 1 s timer fires must not navigate or throw.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
