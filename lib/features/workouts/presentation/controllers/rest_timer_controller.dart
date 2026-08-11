import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class RestTimerState {
  const RestTimerState({this.totalSeconds = 0, this.remainingSeconds = 0});

  final int totalSeconds;
  final int remainingSeconds;

  bool get isRunning => remainingSeconds > 0;

  double get progress =>
      totalSeconds == 0 ? 0 : (remainingSeconds / totalSeconds).clamp(0, 1);
}

class RestTimerController extends Notifier<RestTimerState> {
  Timer? _timer;

  @override
  RestTimerState build() {
    ref.onDispose(() => _timer?.cancel());
    return const RestTimerState();
  }

  void start(int seconds) {
    _timer?.cancel();
    if (seconds <= 0) {
      state = const RestTimerState();
      return;
    }
    state = RestTimerState(totalSeconds: seconds, remainingSeconds: seconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final next = state.remainingSeconds - 1;
      if (next <= 0) {
        timer.cancel();
        state = const RestTimerState();
      } else {
        state = RestTimerState(
          totalSeconds: state.totalSeconds,
          remainingSeconds: next,
        );
      }
    });
  }

  void skip() {
    _timer?.cancel();
    state = const RestTimerState();
  }
}

final restTimerControllerProvider =
    NotifierProvider<RestTimerController, RestTimerState>(
      RestTimerController.new,
    );
