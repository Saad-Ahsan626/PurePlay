class SubtitleFile {
  const SubtitleFile({required this.name, required this.text});

  final String name;
  final String text;

  bool get isSupported =>
      text.isNotEmpty &&
      const ['.srt', '.vtt', '.ass', '.ssa'].any(name.toLowerCase().endsWith);
}
