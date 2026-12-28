import '../domain/entities/video_playback.dart';

/// A readable name for a track, such as "Urdu, Commentary".
String trackName(MediaTrack track, {required int number}) {
  final code = track.language?.toLowerCase();
  final language = _languages[code] ?? code?.toUpperCase();
  final title = track.title?.trim();
  final parts = [
    if (language != null && code != 'und') language,
    if (title != null && title.isNotEmpty && title != language) title,
  ];
  return parts.isEmpty ? 'Track $number' : parts.join(', ');
}

const _languages = {
  'ar': 'Arabic',
  'ara': 'Arabic',
  'bn': 'Bengali',
  'ben': 'Bengali',
  'de': 'German',
  'deu': 'German',
  'ger': 'German',
  'en': 'English',
  'eng': 'English',
  'es': 'Spanish',
  'spa': 'Spanish',
  'fa': 'Persian',
  'fas': 'Persian',
  'per': 'Persian',
  'fr': 'French',
  'fra': 'French',
  'fre': 'French',
  'hi': 'Hindi',
  'hin': 'Hindi',
  'it': 'Italian',
  'ita': 'Italian',
  'ja': 'Japanese',
  'jpn': 'Japanese',
  'ko': 'Korean',
  'kor': 'Korean',
  'pa': 'Punjabi',
  'pan': 'Punjabi',
  'ps': 'Pashto',
  'pus': 'Pashto',
  'pt': 'Portuguese',
  'por': 'Portuguese',
  'ru': 'Russian',
  'rus': 'Russian',
  'sd': 'Sindhi',
  'snd': 'Sindhi',
  'ta': 'Tamil',
  'tam': 'Tamil',
  'te': 'Telugu',
  'tel': 'Telugu',
  'tr': 'Turkish',
  'tur': 'Turkish',
  'ur': 'Urdu',
  'urd': 'Urdu',
  'zh': 'Chinese',
  'zho': 'Chinese',
  'chi': 'Chinese',
};
