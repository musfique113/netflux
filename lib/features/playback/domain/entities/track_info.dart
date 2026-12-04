enum TrackKind { audio, subtitle }

class TrackInfo {
  const TrackInfo({
    required this.id,
    required this.kind,
    this.title,
    this.language,
    this.isExternal = false,
  });

  final String id;
  final TrackKind kind;
  final String? title;
  final String? language;
  final bool isExternal;

  String get label {
    if (title != null && title!.isNotEmpty) {
      return title!;
    }
    if (language != null && language!.isNotEmpty) {
      return language!;
    }
    return kind == TrackKind.audio ? 'Audio $id' : 'Subtitle $id';
  }
}

enum VideoFit { contain, cover, fill }

extension VideoFitLabel on VideoFit {
  String get label {
    switch (this) {
      case VideoFit.contain:
        return 'Fit';
      case VideoFit.cover:
        return 'Fill';
      case VideoFit.fill:
        return 'Stretch';
    }
  }
}

class SubtitleStyle {
  const SubtitleStyle({
    this.fontSize = 20,
    this.color = 0xFFFFFFFF,
    this.backgroundColor = 0xAA000000,
    this.bottomPadding = 24,
  });

  static const SubtitleStyle defaults = SubtitleStyle();

  final double fontSize;
  final int color;
  final int backgroundColor;
  final double bottomPadding;

  SubtitleStyle copyWith({
    double? fontSize,
    int? color,
    int? backgroundColor,
    double? bottomPadding,
  }) {
    return SubtitleStyle(
      fontSize: fontSize ?? this.fontSize,
      color: color ?? this.color,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      bottomPadding: bottomPadding ?? this.bottomPadding,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'fontSize': fontSize,
      'color': color,
      'backgroundColor': backgroundColor,
      'bottomPadding': bottomPadding,
    };
  }

  factory SubtitleStyle.fromJson(Map<String, dynamic> json) {
    return SubtitleStyle(
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 20,
      color: json['color'] as int? ?? 0xFFFFFFFF,
      backgroundColor: json['backgroundColor'] as int? ?? 0xAA000000,
      bottomPadding: (json['bottomPadding'] as num?)?.toDouble() ?? 24,
    );
  }
}

class PlaybackPreferences {
  const PlaybackPreferences({
    this.rate = 1.0,
    this.audioLanguage,
    this.subtitleLanguage,
    this.subtitleStyle = SubtitleStyle.defaults,
    this.fit = VideoFit.contain,
    this.volume = 1.0,
  });

  final double rate;
  final String? audioLanguage;
  final String? subtitleLanguage;
  final SubtitleStyle subtitleStyle;
  final VideoFit fit;
  final double volume;

  PlaybackPreferences copyWith({
    double? rate,
    String? audioLanguage,
    String? subtitleLanguage,
    SubtitleStyle? subtitleStyle,
    VideoFit? fit,
    double? volume,
  }) {
    return PlaybackPreferences(
      rate: rate ?? this.rate,
      audioLanguage: audioLanguage ?? this.audioLanguage,
      subtitleLanguage: subtitleLanguage ?? this.subtitleLanguage,
      subtitleStyle: subtitleStyle ?? this.subtitleStyle,
      fit: fit ?? this.fit,
      volume: volume ?? this.volume,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'rate': rate,
      'audioLanguage': audioLanguage,
      'subtitleLanguage': subtitleLanguage,
      'subtitleStyle': subtitleStyle.toJson(),
      'fit': fit.name,
      'volume': volume,
    };
  }

  factory PlaybackPreferences.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? styleJson =
        json['subtitleStyle'] as Map<String, dynamic>?;
    VideoFit fit = VideoFit.contain;
    final String? fitName = json['fit'] as String?;
    if (fitName != null) {
      for (final VideoFit value in VideoFit.values) {
        if (value.name == fitName) {
          fit = value;
        }
      }
    }
    return PlaybackPreferences(
      rate: (json['rate'] as num?)?.toDouble() ?? 1.0,
      audioLanguage: json['audioLanguage'] as String?,
      subtitleLanguage: json['subtitleLanguage'] as String?,
      subtitleStyle: styleJson == null
          ? SubtitleStyle.defaults
          : SubtitleStyle.fromJson(styleJson),
      fit: fit,
      volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
    );
  }
}
