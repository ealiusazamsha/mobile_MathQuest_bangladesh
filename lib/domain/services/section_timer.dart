/// Child-friendly section countdown + active-time tracker.
///
/// Counts only active learning time. Call [pause] for background, overlays,
/// or compulsory story. Overtime never auto-submits answers.
class SectionTimer {
  SectionTimer({
    required this.sectionId,
    required this.targetSeconds,
    this.allowOvertime = true,
    DateTime? clock,
  })  : _startedAt = clock ?? DateTime.now(),
        _remaining = targetSeconds,
        _clock = clock;

  final String sectionId;
  final int targetSeconds;
  final bool allowOvertime;

  DateTime _startedAt;
  DateTime? _completedAt;
  DateTime? _clock;
  int _remaining;
  int _activeElapsed = 0;
  int _pausedSeconds = 0;
  int _overtimeSeconds = 0;
  bool _paused = false;
  bool _completed = false;
  DateTime? _pauseStarted;

  DateTime get startedAt => _startedAt;
  DateTime? get completedAt => _completedAt;
  int get remainingSeconds => _remaining < 0 ? 0 : _remaining;
  int get activeElapsedSeconds => _activeElapsed;
  int get pausedSeconds => _pausedSeconds;
  int get overtimeSeconds => _overtimeSeconds;
  bool get isPaused => _paused;
  bool get isCompleted => _completed;
  bool get isOvertime => _activeElapsed > targetSeconds;
  bool get targetReached => _activeElapsed >= targetSeconds;

  DateTime _now() => _clock ?? DateTime.now();

  /// Test hook to advance a fake clock.
  void debugSetClock(DateTime value) => _clock = value;

  void tick([int seconds = 1]) {
    if (_completed || _paused || seconds <= 0) return;
    _activeElapsed += seconds;
    if (_activeElapsed <= targetSeconds) {
      _remaining = targetSeconds - _activeElapsed;
    } else {
      _remaining = 0;
      if (allowOvertime) {
        _overtimeSeconds = _activeElapsed - targetSeconds;
      }
    }
  }

  void pause() {
    if (_completed || _paused) return;
    _paused = true;
    _pauseStarted = _now();
  }

  void resume() {
    if (_completed || !_paused) return;
    if (_pauseStarted != null) {
      _pausedSeconds +=
          _now().difference(_pauseStarted!).inSeconds.clamp(0, 86400);
    }
    _paused = false;
    _pauseStarted = null;
  }

  void complete() {
    if (_completed) return;
    if (_paused) resume();
    _completed = true;
    _completedAt = _now();
  }

  Map<String, dynamic> toSnapshot() => {
        'sectionId': sectionId,
        'targetSeconds': targetSeconds,
        'allowOvertime': allowOvertime,
        'startedAt': _startedAt.toIso8601String(),
        'completedAt': _completedAt?.toIso8601String(),
        'remaining': _remaining,
        'activeElapsed': _activeElapsed,
        'pausedSeconds': _pausedSeconds,
        'overtimeSeconds': _overtimeSeconds,
        'paused': _paused,
        'completed': _completed,
      };

  factory SectionTimer.fromSnapshot(Map<String, dynamic> m) {
    final t = SectionTimer(
      sectionId: m['sectionId'] as String,
      targetSeconds: m['targetSeconds'] as int,
      allowOvertime: m['allowOvertime'] as bool? ?? true,
    );
    t._startedAt = DateTime.parse(m['startedAt'] as String);
    final c = m['completedAt'] as String?;
    if (c != null) t._completedAt = DateTime.parse(c);
    t._remaining = m['remaining'] as int;
    t._activeElapsed = m['activeElapsed'] as int;
    t._pausedSeconds = m['pausedSeconds'] as int;
    t._overtimeSeconds = m['overtimeSeconds'] as int;
    t._paused = m['paused'] as bool;
    t._completed = m['completed'] as bool;
    return t;
  }
}

/// Formats durations for EN/BN student-facing copy.
class TimeFormat {
  static String en(int totalSeconds) {
    final s = totalSeconds < 0 ? 0 : totalSeconds;
    final m = s ~/ 60;
    final r = s % 60;
    if (m == 0) return '$r seconds';
    return '$m minute${m == 1 ? '' : 's'} $r second${r == 1 ? '' : 's'}';
  }

  static String bn(int totalSeconds) {
    final s = totalSeconds < 0 ? 0 : totalSeconds;
    final m = s ~/ 60;
    final r = s % 60;
    final md = _bnDigits('$m');
    final rd = _bnDigits('$r');
    if (m == 0) return '$rd সেকেন্ড';
    return '$md মিনিট $rd সেকেন্ড';
  }

  static String mmss(int totalSeconds, {bool banglaDigits = false}) {
    final s = totalSeconds < 0 ? 0 : totalSeconds;
    final text =
        '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
    return banglaDigits ? _bnDigits(text) : text;
  }

  static String _bnDigits(String input) {
    const map = {
      '0': '০',
      '1': '১',
      '2': '২',
      '3': '৩',
      '4': '৪',
      '5': '৫',
      '6': '৬',
      '7': '৭',
      '8': '৮',
      '9': '৯',
    };
    return input.split('').map((c) => map[c] ?? c).join();
  }
}
