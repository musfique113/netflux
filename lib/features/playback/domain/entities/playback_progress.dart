class PlaybackProgress {
  const PlaybackProgress({
    this.profileId = 1,
    required this.mediaFileId,
    required this.positionMs,
    required this.durationMs,
    required this.completed,
    required this.updatedAt,
  });

  final int profileId;
  final int mediaFileId;
  final int positionMs;
  final int durationMs;
  final bool completed;
  final DateTime updatedAt;

  double get fraction => PlaybackMath.fraction(positionMs, durationMs);

  bool get resumable => positionMs > 5000 && !completed;

  PlaybackProgress copyWith({
    int? profileId,
    int? positionMs,
    int? durationMs,
    bool? completed,
    DateTime? updatedAt,
  }) {
    return PlaybackProgress(
      profileId: profileId ?? this.profileId,
      mediaFileId: mediaFileId,
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      completed: completed ?? this.completed,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class PlaybackMath {
  static const double completionThreshold = 0.9;

  static bool isCompleted(int positionMs, int durationMs) {
    if (durationMs <= 0 || positionMs < 0) {
      return false;
    }
    return positionMs * 10 >= durationMs * 9;
  }

  /// Auto-completion requires reaching 90% of [durationMs] AND having
  /// actually played a minimum amount of media in-session so opening a file
  /// or scrubbing near the end does not falsely mark it watched.
  static bool canAutoComplete({
    required int positionMs,
    required int durationMs,
    required int sessionWatchedMs,
    bool resumed = false,
  }) {
    if (!isCompleted(positionMs, durationMs)) {
      return false;
    }
    final int quarterDuration = (durationMs * 0.25).round();
    final int minRequiredMs = resumed
        ? (quarterDuration < 15000 ? quarterDuration : 15000)
        : (quarterDuration < 60000 ? quarterDuration : 60000);
    return sessionWatchedMs >= minRequiredMs && sessionWatchedMs > 0;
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
