class SyncStatus {
  const SyncStatus({
    required this.enabled,
    required this.signedIn,
    this.lastSyncAt,
    this.pendingCount = 0,
    this.lastError,
  });

  final bool enabled;
  final bool signedIn;
  final DateTime? lastSyncAt;
  final int pendingCount;
  final String? lastError;

  factory SyncStatus.disabled() =>
      const SyncStatus(enabled: false, signedIn: false);

  factory SyncStatus.signedOut({int pendingCount = 0}) => SyncStatus(
        enabled: true,
        signedIn: false,
        pendingCount: pendingCount,
      );

  String get label {
    if (!enabled) {
      return 'Sync is off';
    }
    if (!signedIn) {
      return 'Not signed in';
    }
    if (lastError != null) {
      return 'Sync failed';
    }
    if (pendingCount > 0) {
      return '$pendingCount change${pendingCount == 1 ? '' : 's'} waiting to sync';
    }
    if (lastSyncAt == null) {
      return 'Ready to sync';
    }
    return 'Synced';
  }
}
