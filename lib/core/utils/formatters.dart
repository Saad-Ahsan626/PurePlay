String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final seconds = '${duration.inSeconds.remainder(60)}'.padLeft(2, '0');
  return hours > 0
      ? '$hours:${'$minutes'.padLeft(2, '0')}:$seconds'
      : '$minutes:$seconds';
}

String formatSize(int bytes) {
  const mb = 1024 * 1024;
  const gb = mb * 1024;
  if (bytes >= gb) return '${(bytes / gb).toStringAsFixed(1)} GB';
  if (bytes >= mb) return '${(bytes / mb).round()} MB';
  return '${(bytes / 1024).ceil()} KB';
}

String formatCount(int count, String one, String many) =>
    '$count ${count == 1 ? one : many}';
