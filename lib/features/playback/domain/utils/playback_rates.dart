const List<double> kPlaybackRates = <double>[0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

double nextPlaybackRate(double current, {required bool faster}) {
  final int index = kPlaybackRates.indexOf(current);
  final int start = index < 0 ? kPlaybackRates.indexOf(1.0) : index;
  final int next = faster
      ? (start + 1) % kPlaybackRates.length
      : (start - 1 + kPlaybackRates.length) % kPlaybackRates.length;
  return kPlaybackRates[next];
}
