class LyricLine {
  const LyricLine(this.text, {this.time = Duration.zero});

  final String text;
  final Duration time;
}

class Lyrics {
  const Lyrics({required this.lines, required this.isTimed});

  /// In the order they are sung.
  final List<LyricLine> lines;

  /// Whether each line knows when it is sung.
  final bool isTimed;

  /// The line at [position], or -1 before the first one.
  int indexAt(Duration position) =>
      isTimed ? lines.lastIndexWhere((line) => line.time <= position) : -1;
}
