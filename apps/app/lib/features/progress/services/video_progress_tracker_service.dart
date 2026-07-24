import 'package:flutter/foundation.dart';

/// Cross-Platform Video Progress Tracker Service (Loop 22)
/// Normalizes video watch position and percentage updates identically across Flutter Web, iOS, and Android.
class VideoProgressTrackerService extends ChangeNotifier {
  int _currentWatchSeconds = 0;
  int _totalDurationSeconds = 1;
  bool _isCompleted = false;

  int get watchSeconds => _currentWatchSeconds;
  int get durationSeconds => _totalDurationSeconds;
  int get watchPercentage => _totalDurationSeconds > 0
      ? ((_currentWatchSeconds / _totalDurationSeconds) * 100).clamp(0, 100).round()
      : 0;
  bool get isCompleted => _isCompleted;

  void updatePlaybackPosition({
    required int currentPositionSeconds,
    required int totalDurationSeconds,
  }) {
    if (totalDurationSeconds <= 0) return;

    _totalDurationSeconds = totalDurationSeconds;
    if (currentPositionSeconds > _currentWatchSeconds) {
      _currentWatchSeconds = currentPositionSeconds;
    }

    final pct = watchPercentage;
    if (pct >= 90 && !_isCompleted) {
      _isCompleted = true;
    }

    notifyListeners();
  }

  void reset() {
    _currentWatchSeconds = 0;
    _totalDurationSeconds = 1;
    _isCompleted = false;
    notifyListeners();
  }
}
