import 'package:flutter/services.dart';

/// Outside the browser the file content is copied to the clipboard instead.
Future<String> saveTextFile(String name, String content) async {
  await Clipboard.setData(ClipboardData(text: content));
  return 'Copied to the clipboard';
}

void toggleFullscreen() {}

void openMarketingSite(String path) {}
