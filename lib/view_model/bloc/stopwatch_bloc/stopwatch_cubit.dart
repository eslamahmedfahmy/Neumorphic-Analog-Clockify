import 'dart:async';

import 'package:clock_analog/view_model/bloc/stopwatch_bloc/stopwatch_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StopwatchCubit extends Cubit<StopwatchStates> {
  Timer? _timer;
  int hours = 0;
  int min = 0;
  int sec = 0;
  bool isStarted = false;

  StopwatchCubit() : super(StopSate('00', '00', '00'));

  String _two(int value) => value.toString().padLeft(2, '0');

  void _tick(Timer timer) {
    sec++;
    if (sec == 60) {
      sec = 0;
      min++;
    }
    if (min == 60) {
      min = 0;
      hours++;
    }
    emit(StartSate(_two(hours), _two(min), _two(sec)));
  }

  void startTimer() {
    if (isStarted) return;
    isStarted = true;
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);
  }

  void pauseTimer() {
    if (!isStarted) return;
    isStarted = false;
    _timer?.cancel();
    emit(PauseSate(_two(hours), _two(min), _two(sec)));
  }

  /// Continues from the paused time. Same as [startTimer].
  void resumeTimer() => startTimer();

  void stopTimer() {
    isStarted = false;
    sec = 0;
    min = 0;
    hours = 0;
    _timer?.cancel();
    emit(StopSate('00', '00', '00'));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
