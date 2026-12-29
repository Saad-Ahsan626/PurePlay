import 'package:flutter/services.dart';

/// The connection to FilesChannel.kt. Only data sources may use it.
const filesChannel = MethodChannel('pureplay/files');

/// A small file that the user picked.
class TextFile {
  const TextFile({required this.name, required this.text});

  final String name;
  final String text;

  bool endsWithAny(List<String> endings) =>
      text.isNotEmpty && endings.any(name.toLowerCase().endsWith);
}

/// Opens Android's file picker. Null when nothing was picked.
Future<TextFile?> pickTextFile() async {
  final file = await filesChannel.invokeMapMethod<String, String>('pickText');
  return file == null
      ? null
      : TextFile(name: file['name'] ?? '', text: file['text'] ?? '');
}
