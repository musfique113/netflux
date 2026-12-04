const Set<String> _videoExtensions = <String>{
  'mp4',
  'mkv',
  'avi',
  'mov',
  'webm',
  'm4v',
  'wmv',
  'flv',
  'ts',
  'm2ts',
};

const Set<String> _releaseTags = <String>{
  'bluray',
  'bdrip',
  'brrip',
  'webdl',
  'web',
  'dl',
  'webrip',
  'hdrip',
  'dvdrip',
  'hdtv',
  'hdcam',
  'cam',
  'ts',
  'remux',
  'uhd',
  'sdr',
  'x264',
  'x265',
  'h264',
  'h265',
  'hevc',
  'avc',
  'av1',
  'vp9',
  'xvid',
  'divx',
  '10bit',
  '8bit',
  'hdr',
  'hdr10',
  'hdr10plus',
  'dv',
  'dovi',
  'dolby',
  'vision',
  'atmos',
  'dts',
  'dtshd',
  'truehd',
  'aac',
  'aac2',
  'ac3',
  'eac3',
  'ddp',
  'ddp5',
  'dd5',
  'flac',
  'mp3',
  'opus',
  '5ch',
  '7ch',
  'proper',
  'repack',
  'rerip',
  'internal',
  'extended',
  'unrated',
  'theatrical',
  'directors',
  'cut',
  'remastered',
  'imax',
  'multi',
  'dual',
  'audio',
  'subs',
  'subbed',
  'dub',
  'dubbed',
  'complete',
  'season',
  'yify',
  'yts',
  'rarbg',
  'ettv',
  'eztv',
  'nf',
  'amzn',
  'dsnp',
  'hmax',
  'atvp',
  'hulu',
  'criterion',
};

const Set<String> _genericNonMediaTokens = <String>{
  'video',
  'vid',
  'mov',
  'img',
  'dsc',
  'pxl',
  'clip',
  'recording',
  'screen',
  'screencast',
  'capture',
  'sample',
  'trailer',
  'teaser',
  'preview',
  'extras',
  'featurette',
  'untitled',
  'output',
  'export',
  'download',
  'file',
  'movie',
  'episode',
  'show',
};

enum MediaClassification { movie, episode, unknown }

class ParsedFilename {
  const ParsedFilename({
    required this.title,
    required this.isTv,
    required this.classification,
    this.normalizedTitle = '',
    this.year,
    this.season,
    this.episode,
    this.endEpisode,
    this.part,
    this.quality,
    this.resolution,
    this.confidence = 0.0,
    this.isAmbiguous = false,
  });

  final String title;
  final String normalizedTitle;
  final bool isTv;
  final MediaClassification classification;
  final int? year;
  final int? season;
  final int? episode;
  final int? endEpisode;
  final int? part;
  final String? quality;
  final String? resolution;
  final double confidence;
  final bool isAmbiguous;
}

bool isVideoFile(String path) {
  final String lower = path.toLowerCase();
  final int dot = lower.lastIndexOf('.');
  if (dot < 0 || dot == lower.length - 1) {
    return false;
  }
  return _videoExtensions.contains(lower.substring(dot + 1));
}

String fileExtension(String path) {
  final int dot = path.lastIndexOf('.');
  if (dot < 0 || dot == path.length - 1) {
    return '';
  }
  return path.substring(dot + 1).toLowerCase();
}

String _stripBracketedGroups(String raw) {
  return raw.replaceAll(RegExp(r'\[[^\]]*\]'), ' ');
}

String _normalize(String raw) {
  final String noBrackets = _stripBracketedGroups(raw);
  final String spaced = noBrackets.replaceAll(RegExp(r'[._\-()\[\]]'), ' ');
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
    if (RegExp(
      r'^(2160p|1080p|720p|480p|360p|4k|8k|1920x1080|3840x2160|1280x720)$',
    ).hasMatch(lower)) {
      break;
    }
    if (RegExp(r'^(ddp?\d+(\.\d+)?|aac\d*(\.\d+)?|h\.?26[45])$')
        .hasMatch(lower)) {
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
  if (match != null) {
    final String found = match.group(1)!.toLowerCase();
    return found == '4k' ? '4K' : found;
  }
  final RegExpMatch? resMatch = RegExp(
    r'\b(3840x2160|1920x1080|1280x720)\b',
    caseSensitive: false,
  ).firstMatch(normalized);
  if (resMatch != null) {
    switch (resMatch.group(1)!.toLowerCase()) {
      case '3840x2160':
        return '2160p';
      case '1920x1080':
        return '1080p';
      case '1280x720':
        return '720p';
    }
  }
  return null;
}

String? _findResolution(String? quality) {
  switch (quality) {
    case '2160p':
    case '4K':
      return '3840x2160';
    case '1080p':
      return '1920x1080';
    case '720p':
      return '1280x720';
    case '480p':
      return '854x480';
    case '360p':
      return '640x360';
    default:
      return null;
  }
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

int? _extractSeasonFromFolder(String? folderName) {
  if (folderName == null || folderName.trim().isEmpty) return null;
  final String norm = _normalize(folderName);
  final RegExpMatch? match = RegExp(
    r'^(?:season|series|staffel|s)\s*0*(\d{1,3})$',
    caseSensitive: false,
  ).firstMatch(norm);
  if (match != null) {
    return int.tryParse(match.group(1)!);
  }
  return null;
}

int? _extractPart(String normalized) {
  final RegExpMatch? match = RegExp(
    r'\b(?:part|pt|cd|disc|disk)\s*0*(\d{1,2})\b',
    caseSensitive: false,
  ).firstMatch(normalized);
  if (match == null) return null;
  return int.tryParse(match.group(1)!);
}

String _stripPartSuffix(String title) {
  return title
      .replaceAll(
        RegExp(
          r'\b(?:part|pt|cd|disc|disk)\s*0*\d{1,2}\b',
          caseSensitive: false,
        ),
        '',
      )
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

bool _looksGenericOrCameraFile(String rawWithoutExt, String cleanedTitle) {
  final String lowerRaw = rawWithoutExt.trim().toLowerCase();
  if (RegExp(r'^(img|vid|dsc|pxl|mov|clip|video|screen)[_\-\s]?\d+$')
      .hasMatch(lowerRaw)) {
    return true;
  }
  if (RegExp(r'^\d{6,}(?:[_\-\s]\d+)*$').hasMatch(lowerRaw)) {
    return true;
  }
  if (RegExp(r'^\d+$').hasMatch(cleanedTitle.trim())) {
    return true;
  }
  final List<String> words = cleanedTitle
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((String w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return true;
  if (words.every(
    (String w) =>
        _genericNonMediaTokens.contains(w) || RegExp(r'^\d+$').hasMatch(w),
  )) {
    return true;
  }
  return false;
}

ParsedFilename parseMediaPath(String pathOrRelativePath) {
  final List<String> segments = pathOrRelativePath
      .split(RegExp(r'[/\\]+'))
      .where((String s) => s.isNotEmpty)
      .toList();
  if (segments.isEmpty) {
    return const ParsedFilename(
      title: '',
      isTv: false,
      classification: MediaClassification.unknown,
      isAmbiguous: true,
    );
  }
  final String fileName = segments.last;
  final String? parent = segments.length >= 2
      ? segments[segments.length - 2]
      : null;
  final String? grandParent = segments.length >= 3
      ? segments[segments.length - 3]
      : null;
  return parseFilename(
    fileName,
    parentFolder: parent,
    grandParentFolder: grandParent,
  );
}

ParsedFilename parseFilename(
  String fileName, {
  String? parentFolder,
  String? grandParentFolder,
}) {
  final String withoutExt = _stripExtension(fileName);
  final String normalized = _normalize(withoutExt);
  final String? quality = _findQuality(normalized);
  final String? resolution = _findResolution(quality);
  final int? part = _extractPart(normalized);

  // 1. Standard TV episode markers: S01E02, S1EP1, S1 EP2, S01E01E02, S01E01-E02, 1x02
  final RegExp episodePattern = RegExp(
    r'\b[Ss](\d{1,3})[\s._-]*(?:[Ee][Pp]?|[Ee]pisode)[\s._-]*(\d{1,3})(?:[\s._-]*(?:[Ee][Pp]?|-)[\s._-]*(\d{1,3}))?\b|\b(\d{1,3})x(\d{1,3})\b',
  );
  final RegExpMatch? episodeMatch = episodePattern.firstMatch(normalized);
  if (episodeMatch != null) {
    final String prefix = normalized.substring(0, episodeMatch.start).trim();
    final int season = int.parse(
      episodeMatch.group(1) ?? episodeMatch.group(4)!,
    );
    final int episode = int.parse(
      episodeMatch.group(2) ?? episodeMatch.group(5)!,
    );
    final int? endEpisode = episodeMatch.group(3) != null
        ? int.tryParse(episodeMatch.group(3)!)
        : null;
    String title = _cleanTitlePrefix(prefix);
    if (title.isEmpty) {
      final int? folderSeason = _extractSeasonFromFolder(parentFolder);
      final String? showFolder = folderSeason != null
          ? grandParentFolder
          : parentFolder;
      if (showFolder != null) {
        title = _cleanTitlePrefix(showFolder);
      }
    }
    final bool ambiguous = title.isEmpty;
    return ParsedFilename(
      title: title,
      normalizedTitle: title.toLowerCase(),
      isTv: true,
      classification: ambiguous
          ? MediaClassification.unknown
          : MediaClassification.episode,
      season: season,
      episode: episode,
      endEpisode: endEpisode,
      quality: quality,
      resolution: resolution,
      confidence: ambiguous ? 0.3 : 0.95,
      isAmbiguous: ambiguous,
    );
  }

  // 2. "Season X Episode Y" form
  final RegExp verboseEpisode = RegExp(
    r'\bSeason\s*0*(\d{1,3})\s+Episode\s*0*(\d{1,3})\b',
    caseSensitive: false,
  );
  final RegExpMatch? verboseMatch = verboseEpisode.firstMatch(normalized);
  if (verboseMatch != null) {
    final String prefix = normalized.substring(0, verboseMatch.start).trim();
    String title = _cleanTitlePrefix(prefix);
    if (title.isEmpty && parentFolder != null) {
      title = _cleanTitlePrefix(parentFolder);
    }
    final int season = int.parse(verboseMatch.group(1)!);
    final int episode = int.parse(verboseMatch.group(2)!);
    final bool ambiguous = title.isEmpty;
    return ParsedFilename(
      title: title,
      normalizedTitle: title.toLowerCase(),
      isTv: true,
      classification: ambiguous
          ? MediaClassification.unknown
          : MediaClassification.episode,
      season: season,
      episode: episode,
      quality: quality,
      resolution: resolution,
      confidence: ambiguous ? 0.3 : 0.9,
      isAmbiguous: ambiguous,
    );
  }

  // 3. Season folder context (e.g., "Breaking Bad/Season 01/02 - Cat's in the Bag.mkv", "Show/S32/ep2.mkv")
  final int? parentSeason = _extractSeasonFromFolder(parentFolder);
  if (parentSeason != null) {
    final RegExpMatch? epOnly =
        RegExp(r'^(?:(?:[Ee][Pp](?:isode)?|[Ee])\s*)?0*(\d{1,3})\b')
            .firstMatch(normalized) ??
        RegExp(r'\b(?:[Ee][Pp](?:isode)?|[Ee])\s*0*(\d{1,3})\b')
            .firstMatch(normalized);
    if (epOnly != null) {
      final int episode = int.parse(epOnly.group(1)!);
      final String showCandidate = grandParentFolder != null
          ? _cleanTitlePrefix(grandParentFolder)
          : '';
      final bool ambiguous = showCandidate.isEmpty;
      return ParsedFilename(
        title: showCandidate,
        normalizedTitle: showCandidate.toLowerCase(),
        isTv: true,
        classification: ambiguous
            ? MediaClassification.unknown
            : MediaClassification.episode,
        season: parentSeason,
        episode: episode,
        quality: quality,
        resolution: resolution,
        confidence: ambiguous ? 0.35 : 0.85,
        isAmbiguous: ambiguous,
      );
    }
    final String showCandidate = grandParentFolder != null
        ? _cleanTitlePrefix(grandParentFolder)
        : '';
    if (showCandidate.isNotEmpty) {
      return ParsedFilename(
        title: showCandidate,
        normalizedTitle: showCandidate.toLowerCase(),
        isTv: true,
        classification: MediaClassification.episode,
        season: parentSeason,
        quality: quality,
        resolution: resolution,
        confidence: 0.72,
      );
    }
  }

  // 3b. Episode-only marker with folder context (e.g. "Show/ep2.mkv", "Show Episode 03.mkv")
  final RegExpMatch? bareEpMatch = RegExp(
    r'\b(?:[Ee][Pp](?:isode)?)\s*0*(\d{1,3})\b',
  ).firstMatch(normalized);
  if (bareEpMatch != null) {
    final String prefix = normalized.substring(0, bareEpMatch.start).trim();
    String title = _cleanTitlePrefix(prefix);
    if (title.isEmpty && parentFolder != null) {
      title = _cleanTitlePrefix(parentFolder);
    }
    final int episode = int.parse(bareEpMatch.group(1)!);
    final bool ambiguous = title.isEmpty;
    return ParsedFilename(
      title: title,
      normalizedTitle: title.toLowerCase(),
      isTv: true,
      classification: ambiguous
          ? MediaClassification.unknown
          : MediaClassification.episode,
      season: 1,
      episode: episode,
      quality: quality,
      resolution: resolution,
      confidence: ambiguous ? 0.35 : 0.80,
      isAmbiguous: ambiguous,
    );
  }

  // 4. Movie with release year (e.g., "The Matrix (1999) 1080p")
  final Iterable<RegExpMatch> yearMatches = RegExp(r'\b(?:19|20)\d{2}\b')
      .allMatches(normalized);
  if (yearMatches.isNotEmpty) {
    final RegExpMatch last = yearMatches.last;
    final String prefix = normalized.substring(0, last.start).trim();
    final int year = int.parse(last.group(0)!);
    if (prefix.isEmpty) {
      final String folderTitle = parentFolder != null
          ? _cleanTitlePrefix(parentFolder)
          : '';
      if (folderTitle.isNotEmpty &&
          !_looksGenericOrCameraFile(folderTitle, folderTitle)) {
        return ParsedFilename(
          title: folderTitle,
          normalizedTitle: folderTitle.toLowerCase(),
          isTv: false,
          classification: MediaClassification.movie,
          year: year,
          part: part,
          quality: quality,
          resolution: resolution,
          confidence: 0.7,
        );
      }
      return ParsedFilename(
        title: year.toString(),
        normalizedTitle: year.toString(),
        isTv: false,
        classification: MediaClassification.movie,
        year: year,
        part: part,
        quality: quality,
        resolution: resolution,
        confidence: 0.45,
        isAmbiguous: true,
      );
    }
    final String cleaned = _stripPartSuffix(_cleanTitlePrefix(prefix));
    final bool generic = _looksGenericOrCameraFile(withoutExt, cleaned);
    return ParsedFilename(
      title: cleaned,
      normalizedTitle: cleaned.toLowerCase(),
      isTv: false,
      classification: generic
          ? MediaClassification.unknown
          : MediaClassification.movie,
      year: year,
      part: part,
      quality: quality,
      resolution: resolution,
      confidence: generic ? 0.25 : 0.9,
      isAmbiguous: generic,
    );
  }

  // 5. Bare filename without year or episode markers
  String cleaned = _stripPartSuffix(_cleanTitlePrefix(normalized));
  if (_looksGenericOrCameraFile(withoutExt, cleaned)) {
    final String folderTitle = parentFolder != null
        ? _cleanTitlePrefix(parentFolder)
        : '';
    if (folderTitle.isNotEmpty &&
        !_looksGenericOrCameraFile(parentFolder!, folderTitle)) {
      cleaned = _stripPartSuffix(folderTitle);
      return ParsedFilename(
        title: cleaned,
        normalizedTitle: cleaned.toLowerCase(),
        isTv: false,
        classification: MediaClassification.movie,
        part: part,
        quality: quality,
        resolution: resolution,
        confidence: 0.55,
        isAmbiguous: true,
      );
    }
    return ParsedFilename(
      title: cleaned,
      normalizedTitle: cleaned.toLowerCase(),
      isTv: false,
      classification: MediaClassification.unknown,
      part: part,
      quality: quality,
      resolution: resolution,
      confidence: 0.1,
      isAmbiguous: true,
    );
  }

  // A bare name with no year and no episode marker is classified as movie
  // with moderate confidence; very short single-word titles are flagged ambiguous.
  final int wordCount = cleaned
      .split(RegExp(r'\s+'))
      .where((String w) => w.isNotEmpty)
      .length;
  final bool shortAmbiguous = wordCount <= 1 && cleaned.length < 4;
  return ParsedFilename(
    title: cleaned,
    normalizedTitle: cleaned.toLowerCase(),
    isTv: false,
    classification: shortAmbiguous
        ? MediaClassification.unknown
        : MediaClassification.movie,
    part: part,
    quality: quality,
    resolution: resolution,
    confidence: shortAmbiguous ? 0.25 : 0.65,
    isAmbiguous: shortAmbiguous,
  );
}
