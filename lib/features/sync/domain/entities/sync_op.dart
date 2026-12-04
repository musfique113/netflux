enum SyncOpKind {
  progress,
  progressDelete,
  watchlistAdd,
  watchlistRemove,
  preferences,
}

extension SyncOpKindName on SyncOpKind {
  String get name => toString().split('.').last;

  static SyncOpKind? fromName(String value) {
    for (final SyncOpKind kind in SyncOpKind.values) {
      if (kind.name == value) {
        return kind;
      }
    }
    return null;
  }
}

class SyncOp {
  const SyncOp({
    required this.key,
    required this.kind,
    required this.payload,
    required this.createdAt,
  });

  final String key;
  final SyncOpKind kind;
  final String payload;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'key': key,
      'kind': kind.name,
      'payload': payload,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory SyncOp.fromJson(Map<String, dynamic> json) {
    return SyncOp(
      key: json['key'] as String? ?? '',
      kind:
          SyncOpKindName.fromName(json['kind'] as String? ?? '') ??
          SyncOpKind.progress,
      payload: json['payload'] as String? ?? '{}',
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (json['createdAt'] as num?)?.toInt() ?? 0,
      ),
    );
  }
}
