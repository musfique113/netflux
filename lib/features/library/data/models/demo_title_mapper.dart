import '../../../../core/constants/demo_titles.dart';
import '../../domain/entities/media_title.dart';

extension DemoTitleMapper on DemoTitle {
  MediaTitle toMediaTitle() {
    return MediaTitle(
      id: 'demo:$id',
      mediaType: type == DemoTitleType.movie ? MediaType.movie : MediaType.tv,
      title: title,
      year: year,
      genre: genre,
      genres: <String>[genre],
      durationLabel: durationLabel,
      rating: rating,
      overview: overview,
      posterColor: posterColor.toARGB32(),
      progress: progress,
    );
  }
}

List<MediaTitle> demoTitlesAsMedia() =>
    demoTitles.map((DemoTitle d) => d.toMediaTitle()).toList();
