class PlaybackProgress {
  const PlaybackProgress({
    required this.mediaFileId,
    required this.positionMs,
    required this.durationMs,
    required this.completed,
    required this.updatedAt,
  });

  final int mediaFileId;
  final int positionMs;
  final int durationMs;
  final bool completed;
  final DateTime updatedAt;

  double get fraction =>
      PlaybackMath.fraction(positionMs, durationMs);

  bool get resumable => positionMs > 5000 && !completed;

  PlaybackProgress copyWith({
    int? positionMs,
    int? durationMs,
    bool? completed,
    DateTime? updatedAt,
  }) {
    return PlaybackProgress(
      mediaFileId: mediaFileId,
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      completed: completed ?? this.completed,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class PlaybackMath {
  static bool isCompleted(int positionMs, int durationMs) {
    if (durationMs <= 0 || positionMs < 0) {
      return false;
    }
    return positionMs * 10 >= durationMs * 9;
  }

  static double fraction(int positionMs, int durationMs) {
    if (durationMs <= 0) {
      return 0;
    }
    if (positionMs <= 0) {
      return 0;
    }
    final double value = positionMs / durationMs;
    return value > 1 ? 1 : value;
  }
}
