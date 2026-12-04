import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/features/library/domain/entities/media_file.dart';
import 'package:netflux/features/library/domain/entities/media_title.dart';
import 'package:netflux/features/library/domain/utils/filename_parser.dart';
import 'package:netflux/features/library/domain/utils/match_evaluator.dart';

void main() {
  group('MatchEvaluator', () {
    test('auto-accepts exact title, year, and type match', () {
      final ParsedFilename parsed = parseFilename('Inception (2010) 1080p.mkv');
      final MatchEvaluation eval = MatchEvaluator.evaluate(parsed, <MediaTitle>[
        const MediaTitle(
          id: 'tmdb:27205',
          tmdbId: 27205,
          mediaType: MediaType.movie,
          title: 'Inception',
          year: 2010,
        ),
      ]);
      expect(eval.isAutoAccepted, isTrue);
      expect(eval.status, MatchStatus.autoMatched);
      expect(eval.confidence, greaterThanOrEqualTo(0.9));
      expect(eval.candidate?.tmdbId, 27205);
    });

    test('sends wrong-year or weak match to needsReview or unmatched', () {
      final ParsedFilename parsed = parseFilename('Dune (1984) 1080p.mkv');
      final MatchEvaluation eval = MatchEvaluator.evaluate(parsed, <MediaTitle>[
        const MediaTitle(
          id: 'tmdb:438631',
          tmdbId: 438631,
          mediaType: MediaType.movie,
          title: 'Dune',
          year: 2021,
        ),
      ]);
      expect(eval.isAutoAccepted, isFalse);
      expect(eval.status, isNot(MatchStatus.autoMatched));
    });

    test('never auto-accepts unrelated title or unknown classification', () {
      final ParsedFilename unrelated = parseFilename('Nothing Called This.mkv');
      final MatchEvaluation miss = MatchEvaluator.evaluate(
        unrelated,
        <MediaTitle>[
          const MediaTitle(
            id: 'tmdb:550',
            tmdbId: 550,
            mediaType: MediaType.movie,
            title: 'Fight Club',
            year: 1999,
          ),
        ],
      );
      expect(miss.isAutoAccepted, isFalse);
      expect(miss.status, MatchStatus.unmatched);

      final ParsedFilename unknown = parseFilename('IMG_9999.MOV');
      final MatchEvaluation unknownEval = MatchEvaluator.evaluate(
        unknown,
        <MediaTitle>[
          const MediaTitle(
            id: 'tmdb:1',
            tmdbId: 1,
            mediaType: MediaType.movie,
            title: 'IMG 9999',
          ),
        ],
      );
      expect(unknownEval.isAutoAccepted, isFalse);
      expect(unknownEval.status, MatchStatus.unmatched);
    });

    test('prefers TV candidate when file is parsed as episode', () {
      final ParsedFilename parsed = parseFilename('Fargo.S01E01.1080p.mkv');
      final MatchEvaluation eval = MatchEvaluator.evaluate(parsed, <MediaTitle>[
        const MediaTitle(
          id: 'tmdb:275',
          tmdbId: 275,
          mediaType: MediaType.movie,
          title: 'Fargo',
          year: 1996,
        ),
        const MediaTitle(
          id: 'tmdb:60622',
          tmdbId: 60622,
          mediaType: MediaType.tv,
          title: 'Fargo',
          year: 2014,
        ),
      ]);
      expect(eval.isAutoAccepted, isTrue);
      expect(eval.candidate?.tmdbId, 60622);
      expect(eval.candidate?.mediaType, MediaType.tv);
    });
  });
}
