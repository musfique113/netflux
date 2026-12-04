import '../entities/media_file.dart';
import '../entities/media_title.dart';
import 'filename_parser.dart';

class MatchEvaluation {
  const MatchEvaluation({
    required this.candidate,
    required this.confidence,
    required this.status,
  });

  final MediaTitle? candidate;
  final double confidence;
  final MatchStatus status;

  bool get isAutoAccepted =>
      candidate != null && status == MatchStatus.autoMatched;
}

class MatchEvaluator {
  static const double autoAcceptThreshold = 0.75;
  static const double reviewThreshold = 0.45;

  static String _normalizeForComparison(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static Set<String> _tokens(String normalized) {
    if (normalized.isEmpty) return <String>{};
    return normalized.split(' ').where((String t) => t.isNotEmpty).toSet();
  }

  static double scoreCandidate(ParsedFilename parsed, MediaTitle candidate) {
    if (parsed.title.trim().isEmpty) return 0.0;
    final String needle = _normalizeForComparison(parsed.title);
    final String hay = _normalizeForComparison(candidate.title);
    if (needle.isEmpty || hay.isEmpty) return 0.0;

    double score;
    if (needle == hay) {
      score = 0.78;
    } else {
      final Set<String> a = _tokens(needle);
      final Set<String> b = _tokens(hay);
      final int intersection = a.intersection(b).length;
      final int union = a.union(b).length;
      final double jaccard = union == 0 ? 0.0 : intersection / union;
      if (hay.contains(needle) || needle.contains(hay)) {
        score = 0.45 + (jaccard * 0.25);
      } else {
        score = jaccard * 0.55;
      }
    }

    if (parsed.year != null && candidate.year != null) {
      final int diff = (parsed.year! - candidate.year!).abs();
      if (diff == 0) {
        score += 0.20;
      } else if (diff == 1) {
        score += 0.10;
      } else {
        score -= 0.25;
      }
    } else if (parsed.year == null && needle == hay) {
      // Without a year, exact title match needs a small boost only when
      // title is multi-word and unambiguous.
      if (_tokens(needle).length >= 2) {
        score += 0.05;
      }
    }

    if (parsed.classification != MediaClassification.unknown) {
      final bool expectedTv = parsed.isTv;
      final bool candidateTv = candidate.mediaType == MediaType.tv;
      if (expectedTv == candidateTv) {
        score += 0.05;
      } else {
        score -= 0.35;
      }
    }

    if (parsed.isAmbiguous ||
        parsed.classification == MediaClassification.unknown) {
      score = score.clamp(0.0, 0.55);
    }

    return score.clamp(0.0, 1.0);
  }

  static MatchEvaluation evaluate(
    ParsedFilename parsed,
    List<MediaTitle> candidates,
  ) {
    if (candidates.isEmpty ||
        parsed.classification == MediaClassification.unknown ||
        parsed.title.trim().isEmpty) {
      return const MatchEvaluation(
        candidate: null,
        confidence: 0.0,
        status: MatchStatus.unmatched,
      );
    }

    MediaTitle? best;
    double bestScore = -1.0;
    for (final MediaTitle candidate in candidates) {
      final double score = scoreCandidate(parsed, candidate);
      if (score > bestScore) {
        bestScore = score;
        best = candidate;
      }
    }

    if (best == null || bestScore < reviewThreshold) {
      return MatchEvaluation(
        candidate: null,
        confidence: bestScore < 0 ? 0.0 : bestScore,
        status: MatchStatus.unmatched,
      );
    }
    if (bestScore >= autoAcceptThreshold && !parsed.isAmbiguous) {
      return MatchEvaluation(
        candidate: best,
        confidence: bestScore,
        status: MatchStatus.autoMatched,
      );
    }
    return MatchEvaluation(
      candidate: best,
      confidence: bestScore,
      status: MatchStatus.needsReview,
    );
  }
}
