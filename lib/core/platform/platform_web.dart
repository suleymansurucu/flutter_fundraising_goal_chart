import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<String> saveTextFile(String name, String content) async {
  final blob = web.Blob(
    [content.toJS].toJS,
    web.BlobPropertyBag(type: 'text/csv;charset=utf-8'),
  );
  final url = web.URL.createObjectURL(blob);
  web.HTMLAnchorElement()
    ..href = url
    ..download = name
    ..click();
  web.URL.revokeObjectURL(url);
  return 'Downloaded $name';
}

void toggleFullscreen() {
  if (web.document.fullscreenElement != null) {
    web.document.exitFullscreen();
  } else {
    web.document.documentElement?.requestFullscreen();
  }
}

/// The public pages are plain HTML outside this app, so they need a real load.
void openMarketingSite(String path) => web.window.location.assign(path);
