import '../../domain/entities/lyrics.dart';

final _timed = RegExp(
  r'^\s*((?:\[\d{1,3}:\d{1,2}(?:[.:]\d{1,3})?\]\s*)+)(.*)$',
);
final _time = RegExp(r'\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]');
final _tag = RegExp(r'^\s*\[([a-zA-Z#]+):(.*)\]\s*$');

/// Some files also time each word, which isn't shown.
final _wordTime = RegExp(r'<\d{1,3}:\d{1,2}(?:[.:]\d{1,3})?>');

/// Reads an LRC file. Text without times is kept as plain lines.
Lyrics parseLrc(String text) {
  final timed = <LyricLine>[];
  final plain = <LyricLine>[];
  var earlier = Duration.zero;
  for (final row in text.split(RegExp(r'\r\n|\r|\n'))) {
    final tag = _tag.firstMatch(row);
    if (tag != null) {
      if (tag[1]!.toLowerCase() == 'offset') {
        earlier = Duration(milliseconds: int.tryParse(tag[2]!.trim()) ?? 0);
      }
      continue;
    }
    final match = _timed.firstMatch(row);
    if (match == null) {
      plain.add(LyricLine(row.trim()));
      continue;
    }
    final words = match[2]!.replaceAll(_wordTime, '').trim();
    // A line that is sung twice has two times.
    for (final time in _time.allMatches(match[1]!)) {
      timed.add(LyricLine(words, time: _durationOf(time)));
    }
  }
  if (timed.isEmpty) {
    return Lyrics(lines: _trimmed(plain), isTimed: false);
  }
  final lines = [
    for (final line in timed) LyricLine(line.text, time: line.time - earlier),
  ]..sort((a, b) => a.time.compareTo(b.time));
  return Lyrics(lines: lines, isTimed: true);
}

Duration _durationOf(RegExpMatch time) => Duration(
  minutes: int.parse(time[1]!),
  seconds: int.parse(time[2]!),
  // ".5" is half a second and ".50" is too.
  milliseconds: int.parse((time[3] ?? '').padRight(3, '0')),
);

/// Without the empty lines at the start and end.
List<LyricLine> _trimmed(List<LyricLine> lines) {
  final first = lines.indexWhere((line) => line.text.isNotEmpty);
  if (first < 0) return const [];
  final last = lines.lastIndexWhere((line) => line.text.isNotEmpty);
  return lines.sublist(first, last + 1);
}
