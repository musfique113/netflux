const Set<String> _videoExtensions = <String>{
  'mp4',
  'mkv',
  'avi',
  'mov',
  'webm',
  'm4v',
  'wmv',
  'flv',
};

const Set<String> _releaseTags = <String>{
  'bluray',
  'brrip',
  'webdl',
  'web',
  'dl',
  'webrip',
  'hdtv',
  'hdcam',
  'x264',
  'x265',
  'h264',
  'h265',
  'hevc',
  'xvid',
  'hdr',
  'hdr10',
  'dolby',
  'vision',
  'dts',
  'truehd',
  'aac',
  'ac3',
  'eac3',
  'proper',
  'repack',
  'extended',
  'unrated',
  'directors',
  'cut',
  'remastered',
  'multi',
  'subs',
  'subbed',
  'dub',
  'dubbed',
  'complete',
  'season',
};

class ParsedFilename {
  const ParsedFilename({
    required this.title,
    required this.isTv,
    this.year,
    this.season,
    this.episode,
    this.quality,
  });

  final String title;
  final bool isTv;
  final int? year;
  final int? season;
  final int? episode;
  final String? quality;
}

bool isVideoFile(String path) {
  final String lower = path.toLowerCase();
  final int dot = lower.lastIndexOf('.');
  if (dot < 0 || dot == lower.length - 1) {
    return false;
  }
  return _videoExtensions.contains(lower.substring(dot + 1));
}

String _normalize(String raw) {
  final String spaced = raw.replaceAll(RegExp(r'[._\-()\[\]]'), ' ');
  return spaced.replaceAll(RegExp(r'\s+'), ' ').trim();
}

String _titleCase(String input) {
  final List<String> words = input.split(' ');
  return words
      .map((String word) {
        if (word.isEmpty) {
          return word;
        }
        return word[0].toUpperCase() + word.substring(1).toLowerCase();
      })
      .join(' ');
}

String _cleanTitlePrefix(String rawPrefix) {
  final String normalized = _normalize(rawPrefix);
  final List<String> tokens = normalized.split(' ');
  final List<String> kept = <String>[];
  for (final String token in tokens) {
    final String lower = token.toLowerCase();
    if (lower.isEmpty) {
      continue;
    }
    if (_releaseTags.contains(lower)) {
      break;
    }
    if (RegExp(r'^(2160p|1080p|720p|480p|360p|4k)$').hasMatch(lower)) {
      break;
    }
    kept.add(token);
  }
  final String joined = kept.join(' ').trim();
  if (joined.isEmpty) {
    return _titleCase(normalized);
  }
  return _titleCase(joined);
}

String? _findQuality(String normalized) {
  final RegExpMatch? match = RegExp(
    r'\b(2160p|1080p|720p|480p|360p|4k)\b',
    caseSensitive: false,
  ).firstMatch(normalized);
  if (match == null) {
    return null;
  }
  final String found = match.group(1)!.toLowerCase();
  return found == '4k' ? '4K' : found;
}

String _stripExtension(String fileName) {
  final int dot = fileName.lastIndexOf('.');
  if (dot <= 0 || dot == fileName.length - 1) {
    return fileName;
  }
  final String ext = fileName.substring(dot + 1).toLowerCase();
  if (_videoExtensions.contains(ext)) {
    return fileName.substring(0, dot);
  }
  return fileName;
}

ParsedFilename parseFilename(String fileName) {
  final String withoutExt = _stripExtension(fileName);
  final String normalized = _normalize(withoutExt);
  final String? quality = _findQuality(normalized);

  final RegExp episodePattern = RegExp(
    r'\b[Ss](\d{1,2})[Ee](\d{1,2})\b|\b(\d{1,2})x(\d{1,2})\b',
  );
  final RegExpMatch? episodeMatch = episodePattern.firstMatch(normalized);
  if (episodeMatch != null) {
    final String prefix = normalized.substring(0, episodeMatch.start).trim();
    final int season = int.parse(
      episodeMatch.group(1) ?? episodeMatch.group(3)!,
    );
    final int episode = int.parse(
      episodeMatch.group(2) ?? episodeMatch.group(4)!,
    );
    return ParsedFilename(
      title: _cleanTitlePrefix(prefix),
      isTv: true,
      season: season,
      episode: episode,
      quality: quality,
    );
  }

  final Iterable<RegExpMatch> yearMatches = RegExp(
    r'\b(?:19|20)\d{2}\b',
  ).allMatches(normalized);
  if (yearMatches.isNotEmpty) {
    final RegExpMatch last = yearMatches.last;
    final String prefix = normalized.substring(0, last.start).trim();
    final int year = int.parse(last.group(0)!);
    if (prefix.isEmpty) {
      return ParsedFilename(
        title: year.toString(),
        isTv: false,
        year: year,
        quality: quality,
      );
    }
    return ParsedFilename(
      title: _cleanTitlePrefix(prefix),
      isTv: false,
      year: year,
      quality: quality,
    );
  }

  return ParsedFilename(
    title: _cleanTitlePrefix(normalized),
    isTv: false,
    quality: quality,
  );
}
