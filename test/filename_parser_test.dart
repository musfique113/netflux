import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/features/library/domain/utils/filename_parser.dart';

void main() {
  group('parseFilename', () {
    test('movie with year and quality in parentheses', () {
      final ParsedFilename result =
          parseFilename('Dune Part Two (2024) 1080p BluRay x264.mkv');
      expect(result.title, 'Dune Part Two');
      expect(result.year, 2024);
      expect(result.quality, '1080p');
      expect(result.isTv, isFalse);
    });

    test('tv episode with dots and SxxExx', () {
      final ParsedFilename result =
          parseFilename('Breaking.Bad.S01E02.720p.mkv');
      expect(result.title, 'Breaking Bad');
      expect(result.isTv, isTrue);
      expect(result.season, 1);
      expect(result.episode, 2);
      expect(result.quality, '720p');
    });

    test('movie with dots and year', () {
      final ParsedFilename result =
          parseFilename('The.Matrix.1999.1080p.BluRay.mp4');
      expect(result.title, 'The Matrix');
      expect(result.year, 1999);
      expect(result.quality, '1080p');
      expect(result.isTv, isFalse);
    });

    test('tv episode with WEB-DL tag', () {
      final ParsedFilename result =
          parseFilename('Game.of.Thrones.S03E09.1080p.WEB-DL.mkv');
      expect(result.title, 'Game Of Thrones');
      expect(result.isTv, isTrue);
      expect(result.season, 3);
      expect(result.episode, 9);
      expect(result.quality, '1080p');
    });

    test('movie with 2160p HDR', () {
      final ParsedFilename result = parseFilename('Inception (2010) 2160p HDR.mkv');
      expect(result.title, 'Inception');
      expect(result.year, 2010);
      expect(result.quality, '2160p');
    });

    test('tv episode with 4K and spaces', () {
      final ParsedFilename result =
          parseFilename('Stranger Things S02E05 4K.mkv');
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
      final ParsedFilename result =
          parseFilename('Avatar The Way of Water (2022) 1080p.mkv');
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
      final ParsedFilename result =
          parseFilename('No Country for Old Men (2007).mkv');
      expect(result.title, 'No Country For Old Men');
      expect(result.year, 2007);
      expect(result.quality, isNull);
    });

    test('movie with release tags but no quality', () {
      final ParsedFilename result =
          parseFilename('Some.Movie.2023.WEB-DL.x264.mkv');
      expect(result.title, 'Some Movie');
      expect(result.year, 2023);
      expect(result.quality, isNull);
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
