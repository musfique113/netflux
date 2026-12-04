import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/features/library/domain/utils/filename_parser.dart';

void main() {
  group('parseFilename', () {
    test('movie with year and quality in parentheses', () {
      final ParsedFilename result = parseFilename(
        'Dune Part Two (2024) 1080p BluRay x264.mkv',
      );
      expect(result.title, 'Dune Part Two');
      expect(result.year, 2024);
      expect(result.quality, '1080p');
      expect(result.isTv, isFalse);
      expect(result.classification, MediaClassification.movie);
    });

    test('tv episode with dots and SxxExx', () {
      final ParsedFilename result = parseFilename(
        'Breaking.Bad.S01E02.720p.mkv',
      );
      expect(result.title, 'Breaking Bad');
      expect(result.isTv, isTrue);
      expect(result.classification, MediaClassification.episode);
      expect(result.season, 1);
      expect(result.episode, 2);
      expect(result.quality, '720p');
    });

    test('movie with dots and year', () {
      final ParsedFilename result = parseFilename(
        'The.Matrix.1999.1080p.BluRay.mp4',
      );
      expect(result.title, 'The Matrix');
      expect(result.year, 1999);
      expect(result.quality, '1080p');
      expect(result.isTv, isFalse);
    });

    test('tv episode with WEB-DL tag', () {
      final ParsedFilename result = parseFilename(
        'Game.of.Thrones.S03E09.1080p.WEB-DL.mkv',
      );
      expect(result.title, 'Game Of Thrones');
      expect(result.isTv, isTrue);
      expect(result.season, 3);
      expect(result.episode, 9);
      expect(result.quality, '1080p');
    });

    test('movie with 2160p HDR', () {
      final ParsedFilename result = parseFilename(
        'Inception (2010) 2160p HDR.mkv',
      );
      expect(result.title, 'Inception');
      expect(result.year, 2010);
      expect(result.quality, '2160p');
      expect(result.resolution, '3840x2160');
    });

    test('tv episode with 4K and spaces', () {
      final ParsedFilename result = parseFilename(
        'Stranger Things S02E05 4K.mkv',
      );
      expect(result.title, 'Stranger Things');
      expect(result.isTv, isTrue);
      expect(result.season, 2);
      expect(result.episode, 5);
      expect(result.quality, '4K');
    });

    test('movie with year and 720p', () {
      final ParsedFilename result = parseFilename('Interstellar.2014.720p.mp4');
      expect(result.title, 'Interstellar');
      expect(result.year, 2014);
      expect(result.quality, '720p');
    });

    test('tv episode with 480p', () {
      final ParsedFilename result = parseFilename('The Office S01E01 480p.avi');
      expect(result.title, 'The Office');
      expect(result.isTv, isTrue);
      expect(result.season, 1);
      expect(result.episode, 1);
      expect(result.quality, '480p');
    });

    test('movie with multi-word title and year', () {
      final ParsedFilename result = parseFilename(
        'Avatar The Way of Water (2022) 1080p.mkv',
      );
      expect(result.title, 'Avatar The Way Of Water');
      expect(result.year, 2022);
      expect(result.quality, '1080p');
    });

    test('tv episode with 1x02 form', () {
      final ParsedFilename result = parseFilename('Breaking Bad 1x02 720p.mkv');
      expect(result.title, 'Breaking Bad');
      expect(result.isTv, isTrue);
      expect(result.season, 1);
      expect(result.episode, 2);
      expect(result.quality, '720p');
    });

    test('movie without quality', () {
      final ParsedFilename result = parseFilename(
        'No Country for Old Men (2007).mkv',
      );
      expect(result.title, 'No Country For Old Men');
      expect(result.year, 2007);
      expect(result.quality, isNull);
    });

    test('movie with release tags but no quality', () {
      final ParsedFilename result = parseFilename(
        'Some.Movie.2023.WEB-DL.x264.mkv',
      );
      expect(result.title, 'Some Movie');
      expect(result.year, 2023);
      expect(result.quality, isNull);
    });

    test('season folder context extracts show, season, and episode', () {
      final ParsedFilename result = parseMediaPath(
        'Breaking Bad/Season 01/02 - Cats in the Bag.mkv',
      );
      expect(result.title, 'Breaking Bad');
      expect(result.isTv, isTrue);
      expect(result.classification, MediaClassification.episode);
      expect(result.season, 1);
      expect(result.episode, 2);
    });

    test('short S02 folder with E05 filename', () {
      final ParsedFilename result = parseMediaPath('The Office/S02/E05.mp4');
      expect(result.title, 'The Office');
      expect(result.isTv, isTrue);
      expect(result.season, 2);
      expect(result.episode, 5);
    });

    test('verbose Season X Episode Y format', () {
      final ParsedFilename result = parseFilename(
        'Dark Season 1 Episode 3 1080p.mkv',
      );
      expect(result.title, 'Dark');
      expect(result.isTv, isTrue);
      expect(result.season, 1);
      expect(result.episode, 3);
    });

    test('multi-episode S01E01E02 and S01E01-E02', () {
      final ParsedFilename a = parseFilename('Lost.S01E01E02.1080p.mkv');
      expect(a.title, 'Lost');
      expect(a.season, 1);
      expect(a.episode, 1);
      expect(a.endEpisode, 2);

      final ParsedFilename b = parseFilename('Lost.S01E03-E04.720p.mkv');
      expect(b.season, 1);
      expect(b.episode, 3);
      expect(b.endEpisode, 4);
    });

    test('parses s1ep1, s32ep1, and folder-based s1/s32/ep2 layouts', () {
      final ParsedFilename a = parseFilename('Dark.s1ep1.mkv');
      expect(a.isTv, isTrue);
      expect(a.title, 'Dark');
      expect(a.season, 1);
      expect(a.episode, 1);

      final ParsedFilename b = parseFilename('Naruto s32ep12 1080p.mp4');
      expect(b.isTv, isTrue);
      expect(b.title, 'Naruto');
      expect(b.season, 32);
      expect(b.episode, 12);

      final ParsedFilename c = parseMediaPath('Bleach/s32/ep2.mkv');
      expect(c.isTv, isTrue);
      expect(c.title, 'Bleach');
      expect(c.season, 32);
      expect(c.episode, 2);

      final ParsedFilename d = parseMediaPath('Bleach/s1/ep1.mp4');
      expect(d.isTv, isTrue);
      expect(d.title, 'Bleach');
      expect(d.season, 1);
      expect(d.episode, 1);

      final ParsedFilename e = parseMediaPath('Bleach/S32/Pilot.mkv');
      expect(e.isTv, isTrue);
      expect(e.title, 'Bleach');
      expect(e.season, 32);
      expect(e.episode, isNull);
    });

    test('multi-part movie strips part marker from search title', () {
      final ParsedFilename result = parseFilename(
        'Dune.2021.Part.1.1080p.REMUX.ATMOS.mkv',
      );
      expect(result.title, 'Dune');
      expect(result.year, 2021);
      expect(result.part, 1);
      expect(result.isTv, isFalse);
    });

    test('strips bracketed release groups and modern audio/video tags', () {
      final ParsedFilename result = parseFilename(
        '[YTS.MX] Arrival (2016) 1080p 10bit DDP5.1 HEVC.mkv',
      );
      expect(result.title, 'Arrival');
      expect(result.year, 2016);
      expect(result.quality, '1080p');
    });

    test('generic camera or ambiguous filenames are classified unknown', () {
      for (final String name in <String>[
        'IMG_1234.MOV',
        'VID_20250101.mp4',
        'sample.mkv',
        'clip.mp4',
        '123456.mp4',
      ]) {
        final ParsedFilename parsed = parseFilename(name);
        expect(parsed.classification, MediaClassification.unknown);
        expect(parsed.isAmbiguous, isTrue);
      }
    });
  });

  group('isVideoFile', () {
    test('recognises common video extensions', () {
      expect(isVideoFile('movie.mp4'), isTrue);
      expect(isVideoFile('episode.MKV'), isTrue);
      expect(isVideoFile('clip.webm'), isTrue);
      expect(isVideoFile('notes.txt'), isFalse);
      expect(isVideoFile('poster.jpg'), isFalse);
      expect(isVideoFile('noextension'), isFalse);
    });
  });
}
