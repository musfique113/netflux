import 'package:material_ui/material_ui.dart';


enum DemoTitleType { movie, series }

class DemoTitle {
  const DemoTitle({
    required this.id,
    required this.title,
    required this.year,
    required this.genre,
    required this.type,
    required this.durationLabel,
    required this.rating,
    required this.overview,
    required this.posterColor,
    this.progress,
  });

  final String id;
  final String title;
  final int year;
  final String genre;
  final DemoTitleType type;
  final String durationLabel;
  final double rating;
  final String overview;
  final Color posterColor;
  final double? progress;

  String get typeLabel => type == DemoTitleType.movie ? 'Movie' : 'Series';
}

const DemoTitle featuredTitle = DemoTitle(
  id: 'neon-harbor',
  title: 'Neon Harbor',
  year: 2026,
  genre: 'Sci-Fi Thriller',
  type: DemoTitleType.movie,
  durationLabel: '2h 14m',
  rating: 8.4,
  overview:
      'A salvage pilot discovers a signal buried under the drowned city, and every crew that went looking for it never came back.',
  posterColor: Color(0xFF1F4E5F),
);

const List<DemoTitle> demoTitles = <DemoTitle>[
  DemoTitle(
    id: 'neon-harbor',
    title: 'Neon Harbor',
    year: 2026,
    genre: 'Sci-Fi Thriller',
    type: DemoTitleType.movie,
    durationLabel: '2h 14m',
    rating: 8.4,
    overview:
        'A salvage pilot discovers a signal buried under the drowned city, and every crew that went looking for it never came back.',
    posterColor: Color(0xFF1F4E5F),
    progress: 0.62,
  ),
  DemoTitle(
    id: 'the-cartographer',
    title: 'The Cartographer',
    year: 2025,
    genre: 'Drama',
    type: DemoTitleType.series,
    durationLabel: '2 Seasons',
    rating: 9.1,
    overview:
        'A mapmaker for a forgotten empire redraws borders that powerful people would rather leave blurred.',
    posterColor: Color(0xFF8E2B3B),
    progress: 0.35,
  ),
  DemoTitle(
    id: 'static-bloom',
    title: 'Static Bloom',
    year: 2026,
    genre: 'Mystery',
    type: DemoTitleType.series,
    durationLabel: '1 Season',
    rating: 7.8,
    overview:
        'A late-night radio host takes a call from a listener describing a crime that has not happened yet.',
    posterColor: Color(0xFF4A5D23),
  ),
  DemoTitle(
    id: 'paper-suns',
    title: 'Paper Suns',
    year: 2024,
    genre: 'Romance',
    type: DemoTitleType.movie,
    durationLabel: '1h 52m',
    rating: 8.0,
    overview:
        'Two rival festival organizers in a small coastal town keep sabotaging each other until the whole summer depends on them cooperating.',
    posterColor: Color(0xFF8A5A1E),
  ),
  DemoTitle(
    id: 'echo-valley',
    title: 'Echo Valley',
    year: 2025,
    genre: 'Thriller',
    type: DemoTitleType.movie,
    durationLabel: '2h 3m',
    rating: 7.6,
    overview:
        'A mountain rescue volunteer hears her own voice on a distress call from a ridge she has never climbed.',
    posterColor: Color(0xFF5B3A8E),
    progress: 0.18,
  ),
  DemoTitle(
    id: 'the-glass-sea',
    title: 'The Glass Sea',
    year: 2026,
    genre: 'Documentary',
    type: DemoTitleType.series,
    durationLabel: '3 Seasons',
    rating: 8.9,
    overview:
        'An expedition films the strangest ecosystems on Earth, from salt flats that mirror the sky to caves lit by living light.',
    posterColor: Color(0xFF264653),
  ),
  DemoTitle(
    id: 'night-shift-nine',
    title: 'Night Shift Nine',
    year: 2025,
    genre: 'Comedy',
    type: DemoTitleType.series,
    durationLabel: '2 Seasons',
    rating: 8.2,
    overview:
        'The overnight crew of a 24-hour diner turns the quiet hours into a small, stubborn family.',
    posterColor: Color(0xFF2E5E4E),
  ),
  DemoTitle(
    id: 'the-hollow-mile',
    title: 'The Hollow Mile',
    year: 2024,
    genre: 'Horror',
    type: DemoTitleType.movie,
    durationLabel: '1h 47m',
    rating: 7.1,
    overview:
        'A road crew repaving a desert highway finds a mile of road that does not appear on any map.',
    posterColor: Color(0xFF7A1E2B),
  ),
  DemoTitle(
    id: 'solar-drift',
    title: 'Solar Drift',
    year: 2026,
    genre: 'Sci-Fi',
    type: DemoTitleType.movie,
    durationLabel: '2h 21m',
    rating: 8.7,
    overview:
        'The last freighter on the Earth-Mars run takes on one passenger too many, and a cargo manifest that does not add up.',
    posterColor: Color(0xFF1F4E5F),
  ),
  DemoTitle(
    id: 'the-winter-circuit',
    title: 'The Winter Circuit',
    year: 2025,
    genre: 'Drama',
    type: DemoTitleType.series,
    durationLabel: '1 Season',
    rating: 8.3,
    overview:
        'A retired rally driver comes back for one last season to teach her daughter the roads that made her.',
    posterColor: Color(0xFF4A5D23),
    progress: 0.81,
  ),
  DemoTitle(
    id: 'low-tide',
    title: 'Low Tide',
    year: 2024,
    genre: 'Crime',
    type: DemoTitleType.series,
    durationLabel: '2 Seasons',
    rating: 8.5,
    overview:
        'A fishing-town detective solves cases the tide keeps washing back onto her shore.',
    posterColor: Color(0xFF264653),
  ),
  DemoTitle(
    id: 'the-signal-room',
    title: 'The Signal Room',
    year: 2026,
    genre: 'Sci-Fi Thriller',
    type: DemoTitleType.movie,
    durationLabel: '1h 58m',
    rating: 7.9,
    overview:
        'Three analysts in a windowless room must decide, in one night, whether a signal from deep space is a greeting or a warning.',
    posterColor: Color(0xFF5B3A8E),
  ),
];

List<DemoTitle> get trendingTitles => demoTitles.sublist(0, 8);

List<DemoTitle> get continueWatchingTitles =>
    demoTitles.where((DemoTitle title) => title.progress != null).toList();

DemoTitle? demoTitleById(String id) {
  for (final DemoTitle title in demoTitles) {
    if (title.id == id) {
      return title;
    }
  }
  return null;
}
