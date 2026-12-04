// Real TMDB data fetched 2026-12-04 for screenshot goldens.
// Poster/backdrop bytes live in test/testdata/posters/ and are served
// to the app by the HttpOverrides in screenshot_test.dart.
import 'package:netflux/features/library/domain/entities/media_title.dart';

const List<MediaTitle> realTrendingTitles = <MediaTitle>[
  MediaTitle(
    id: 'tmdb:1003596',
    tmdbId: 1003596,
    mediaType: MediaType.movie,
    title: 'Avengers: Doomsday',
    year: 2026,
    genre: 'Science Fiction',
    genres: <String>['Science Fiction', 'Action', 'Adventure'],
    rating: 0,
    overview: 'Beloved heroes from three distinct universes are set on a deadly collision course and face an existential threat unlike anything they\'ve ever encountered.',
    posterUrl:
        'https://image.tmdb.org/t/p/w500/jzPwsojjFStf5lR5Nm07w2hH56G.jpg',
    backdropUrl:
        'https://image.tmdb.org/t/p/w780/rObL4of4eFA8yWaN9pRFo9aOVNi.jpg',
  ),
  MediaTitle(
    id: 'tmdb:1137888',
    tmdbId: 1137888,
    mediaType: MediaType.movie,
    title: 'The Man with the Bag',
    year: 2026,
    genre: 'Family',
    genres: <String>['Family', 'Comedy', 'Action', 'Fantasy'],
    rating: 6.1,
    overview: 'When Santa\'s iconic red bag is stolen by a rogue elf with a grudge, Christmas is suddenly at risk. With his biggest night of the year fast-approaching, Santa recruits a thief from his \'Naughty List\' who quickly assembles a crew of criminally skilled misfits - with a little help from elves and reindeer - to pull off the most unexpected heist of their lives.',
    posterUrl:
        'https://image.tmdb.org/t/p/w500/s5nq2q5tB9N0nUYsZE9LR1BuQw6.jpg',
    backdropUrl:
        'https://image.tmdb.org/t/p/w780/zSF3Rp1n4NRwI0tn91WXBJQxnXa.jpg',
  ),
  MediaTitle(
    id: 'tmdb:1170608',
    tmdbId: 1170608,
    mediaType: MediaType.movie,
    title: 'Dune: Part Three',
    year: 2026,
    genre: 'Science Fiction',
    genres: <String>['Science Fiction', 'Adventure'],
    rating: 0,
    overview: 'Nearly two decades after he seized control of the Imperium, Paul Atreides is now a ruthless Emperor, and must face the consequences of his reign as old allies return, terrifying new threats emerge, and betrayal lurks in every shadow. Haunted by visions of Imperial collapse and the reappearance of his long-lost love, Paul is drawn into a sweeping conspiracy, with Chani at the heart of its unfolding mystery. As enemies close in, Paul must confront the true cost of power and the fate of those he loves the most.',
    posterUrl:
        'https://image.tmdb.org/t/p/w500/d43fvHQsIMa4kpyhKXw0haEJIvI.jpg',
    backdropUrl:
        'https://image.tmdb.org/t/p/w780/i5E9H7Ik0u61ylDDTbmUpTL3Yw.jpg',
  ),
  MediaTitle(
    id: 'tmdb:1255833',
    tmdbId: 1255833,
    mediaType: MediaType.movie,
    title: 'Whalefall',
    year: 2026,
    genre: 'Thriller',
    genres: <String>['Thriller'],
    rating: 7.1,
    overview: 'Following the death of his father, Jay Gardiner goes diving off the central Coast of California in search of his remains, but is swallowed by a massive sperm whale. While trapped inside its belly with only one hour of oxygen left, Jay comes to realize that the hard-earned lessons his father imparted may be the key to his escape.',
    posterUrl:
        'https://image.tmdb.org/t/p/w500/vjTYUTgh9nO88i6HZ4YPRhiFL05.jpg',
    backdropUrl:
        'https://image.tmdb.org/t/p/w780/uCA9Uz9Iq7PxCc21S5cRrjyEn2x.jpg',
  ),
  MediaTitle(
    id: 'tmdb:1153576',
    tmdbId: 1153576,
    mediaType: MediaType.movie,
    title: 'Street Fighter',
    year: 2026,
    genre: 'Action',
    genres: <String>['Action', 'Fantasy'],
    rating: 6.4,
    overview: 'In 1993, estranged Street Fighters Ryu and Ken Masters are thrown back into combat when the mysterious Chun-Li recruits them for the next World Warrior Tournament: a brutal clash of fists, fate, and fury. But behind this battle royale lies a deadly conspiracy that forces them to face off against each other and the demons of their past. And if they don\'t, it\'s GAME OVER!',
    posterUrl:
        'https://image.tmdb.org/t/p/w500/dJPT2Uf12X6aFg8i5N67NTpIZ9t.jpg',
    backdropUrl:
        'https://image.tmdb.org/t/p/w780/4ZQoQ5OeTHI2gsKMwRhb6UStG6y.jpg',
  ),
  MediaTitle(
    id: 'tmdb:1379537',
    tmdbId: 1379537,
    mediaType: MediaType.movie,
    title: 'The Gallerist',
    year: 2026,
    genre: 'Comedy',
    genres: <String>['Comedy', 'Drama'],
    rating: 6.2,
    overview: 'Desperate to save her career, an opportunistic gallerist passes off a corpse as art at Art Basel Miami, drawing the attention of influencers and police.',
    posterUrl:
        'https://image.tmdb.org/t/p/w500/i6UlG5u8BTsbsSnjFvcoqy68gDH.jpg',
    backdropUrl:
        'https://image.tmdb.org/t/p/w780/u4CvavtqC4kDAcnyZ1TBJ6Ne2Cm.jpg',
  ),
  MediaTitle(
    id: 'tmdb:171802',
    tmdbId: 171802,
    mediaType: MediaType.tv,
    title: 'Blade Runner 2099',
    year: 2026,
    genre: 'Sci-Fi & Fantasy',
    genres: <String>['Sci-Fi & Fantasy', 'Drama'],
    rating: 6.2,
    overview: 'Fifty years after the events of Blade Runner 2049, Los Angeles has been reborn, just not by humanity. Cora, a fugitive in a final bid to stop running, takes on one last identity: a Blade Runner. Forced to partner with Olwen, a Replicant days from dying, she hunts down a runaway hiding a truth that could collapse their fragile city.',
    posterUrl:
        'https://image.tmdb.org/t/p/w500/d8IKBDXQvj3d6clsjqydT4xcw14.jpg',
    backdropUrl:
        'https://image.tmdb.org/t/p/w780/rACaCUxa8WAxkqdpZl0vGqBmIJg.jpg',
  ),
  MediaTitle(
    id: 'tmdb:969681',
    tmdbId: 969681,
    mediaType: MediaType.movie,
    title: 'Spider-Man: Brand New Day',
    year: 2026,
    genre: 'Science Fiction',
    genres: <String>['Science Fiction', 'Action', 'Adventure'],
    rating: 8.4,
    overview: 'Fighting crime full-time as Spider-Man in a world that doesn\'t remember him—and the pressure of seeing his old friends move on without him—sparks a change in Peter Parker he may not have the power to control. But that transformation might also be the only thing that can stop a shocking new threat to the city and those he loves - a powerful villain no one can even see.',
    posterUrl:
        'https://image.tmdb.org/t/p/w500/bjiS5ipwxb9JFy3XRRN4OAilSeX.jpg',
    backdropUrl:
        'https://image.tmdb.org/t/p/w780/r08LxMJCbf1SiJIWeyH9aJmdqwC.jpg',
  ),
];

const List<MediaTitle> realDuneSearchTitles = <MediaTitle>[
  MediaTitle(
    id: 'tmdb:438631',
    tmdbId: 438631,
    mediaType: MediaType.movie,
    title: 'Dune',
    year: 2021,
    genre: 'Science Fiction',
    genres: <String>['Science Fiction', 'Adventure'],
    rating: 7.8,
    overview: 'Paul Atreides, a brilliant and gifted young man born into a great destiny beyond his understanding, must travel to the most dangerous planet in the universe to ensure the future of his family and his people. As malevolent forces explode into conflict over the planet\'s exclusive supply of the most precious resource in existence - a commodity capable of unlocking humanity\'s greatest potential - only those who can conquer their fear will survive.',
    posterUrl:
        'https://image.tmdb.org/t/p/w500/v1tRXZ4JtD2Iv6fjkPvT4GiwslV.jpg',
    backdropUrl:
        'https://image.tmdb.org/t/p/w780/xS0g3s4blsiPmtpjjb7chFjI1ip.jpg',
  ),
  MediaTitle(
    id: 'tmdb:90228',
    tmdbId: 90228,
    mediaType: MediaType.tv,
    title: 'Dune: Prophecy',
    year: 2024,
    genre: 'Sci-Fi & Fantasy',
    genres: <String>['Sci-Fi & Fantasy', 'Drama', 'Action & Adventure'],
    rating: 7.2,
    overview: 'Ten thousand years before the ascension of Paul Atreides, sisters Valya and Tula Harkonnen establish the fabled sect and female order that would become known as the Bene Gesserit to control the future of humankind.',
    posterUrl:
        'https://image.tmdb.org/t/p/w500/oWVohNsxkxA3u92EzRo8fTuXIS0.jpg',
    backdropUrl:
        'https://image.tmdb.org/t/p/w780/lBoHzOgft2QfpjkVVvZCqeM4ttT.jpg',
  ),
  MediaTitle(
    id: 'tmdb:1170608',
    tmdbId: 1170608,
    mediaType: MediaType.movie,
    title: 'Dune: Part Three',
    year: 2026,
    genre: 'Science Fiction',
    genres: <String>['Science Fiction', 'Adventure'],
    rating: 0,
    overview: 'Nearly two decades after he seized control of the Imperium, Paul Atreides is now a ruthless Emperor, and must face the consequences of his reign as old allies return, terrifying new threats emerge, and betrayal lurks in every shadow. Haunted by visions of Imperial collapse and the reappearance of his long-lost love, Paul is drawn into a sweeping conspiracy, with Chani at the heart of its unfolding mystery. As enemies close in, Paul must confront the true cost of power and the fate of those he loves the most.',
    posterUrl:
        'https://image.tmdb.org/t/p/w500/d43fvHQsIMa4kpyhKXw0haEJIvI.jpg',
    backdropUrl:
        'https://image.tmdb.org/t/p/w780/i5E9H7Ik0u61ylDDTbmUpTL3Yw.jpg',
  ),
  MediaTitle(
    id: 'tmdb:693134',
    tmdbId: 693134,
    mediaType: MediaType.movie,
    title: 'Dune: Part Two',
    year: 2024,
    genre: 'Science Fiction',
    genres: <String>['Science Fiction', 'Adventure'],
    rating: 8.1,
    overview: 'Follow the mythic journey of Paul Atreides as he unites with Chani and the Fremen while on a path of revenge against the conspirators who destroyed his family. Facing a choice between the love of his life and the fate of the known universe, Paul endeavors to prevent a terrible future only he can foresee.',
    posterUrl:
        'https://image.tmdb.org/t/p/w500/6izwz7rsy95ARzTR3poZ8H6c5pp.jpg',
    backdropUrl:
        'https://image.tmdb.org/t/p/w780/eZ239CUp1d6OryZEBPnO2n87gMG.jpg',
  ),
  MediaTitle(
    id: 'tmdb:841',
    tmdbId: 841,
    mediaType: MediaType.movie,
    title: 'Dune',
    year: 1984,
    genre: 'Action',
    genres: <String>['Action', 'Science Fiction', 'Adventure'],
    rating: 6.2,
    overview: 'In the year 10,191, the most precious substance in the universe is the spice Melange. The spice extends life. The spice expands consciousness. The spice is vital to space travel.  The spice exists on only one planet in the entire universe, the vast desert planet Arrakis, also known as Dune.  Its native inhabitants, the Fremen, have long held a prophecy that a man would come, a messiah who would lead them to true freedom.',
    posterUrl:
        'https://image.tmdb.org/t/p/w500/4kJmUCE7mkVJjXa7A0g2rY4IGTm.jpg',
    backdropUrl:
        'https://image.tmdb.org/t/p/w780/5wJ2tckpvwcxGCAgZiccodwEJpf.jpg',
  ),
  MediaTitle(
    id: 'tmdb:19566',
    tmdbId: 19566,
    mediaType: MediaType.tv,
    title: 'Frank Herbert\'s Dune',
    year: 2000,
    genre: 'Sci-Fi & Fantasy',
    genres: <String>['Sci-Fi & Fantasy', 'Action & Adventure', 'Drama'],
    rating: 6.8,
    overview: 'In the year 10,191, the most precious substance in the universe is the spice Melange. The spice extends life. The spice expands consciousness. The spice is vital to space travel. The spice exists on only one planet in the entire universe, the vast desert planet Arrakis, also known as Dune. Its native inhabitants, the Fremen, have long held a prophecy that a man would come, a messiah who would lead them to true freedom.',
    posterUrl:
        'https://image.tmdb.org/t/p/w500/iIf5XeuuBKPtG6H7MfWLirbJGrQ.jpg',
    backdropUrl:
        'https://image.tmdb.org/t/p/w780/rAJmWCqmEeRwlV5CxzbeQ3lSN5N.jpg',
  ),
];

const MediaTitle dunePartTwoDetailed = MediaTitle(
  id: 'tmdb:693134',
  tmdbId: 693134,
  mediaType: MediaType.movie,
  title: 'Dune: Part Two',
  year: 2024,
  genre: 'Science Fiction',
  genres: <String>['Science Fiction', 'Adventure'],
  rating: 8.1,
  overview: 'Follow the mythic journey of Paul Atreides as he unites with Chani and the Fremen while on a path of revenge against the conspirators who destroyed his family. Facing a choice between the love of his life and the fate of the known universe, Paul endeavors to prevent a terrible future only he can foresee.',
  posterUrl: 'https://image.tmdb.org/t/p/w500/6izwz7rsy95ARzTR3poZ8H6c5pp.jpg',
  backdropUrl:
      'https://image.tmdb.org/t/p/w780/eZ239CUp1d6OryZEBPnO2n87gMG.jpg',
  cast: <String>[
    'Timothée Chalamet',
    'Zendaya',
    'Rebecca Ferguson',
    'Javier Bardem',
    'Josh Brolin',
    'Austin Butler',
    'Florence Pugh',
    'Dave Bautista',
  ],
  durationLabel: '2h 47m',
);
