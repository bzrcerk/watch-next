import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'show.dart';

// R30: the last good search, saved as one file:
//   Documents/shows_cache.json = {"query": "...", "items": [show, ...]}
// Documents, never Temporary: the system may clear Temporary.
// Built in: main.dart. Used by: HttpShowsRepository.
// Tests replace it with an in-memory fake (tests never touch the disk).
class ShowsCache {
  const ShowsCache();

  static const fileName = 'shows_cache.json';

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}${Platform.pathSeparator}$fileName');
  }

  Future<void> write(String query, List<Show> items) async {
    final file = await _file();
    await file.writeAsString(
      jsonEncode({
        'query': query,
        'items': [for (final show in items) show.toJson()],
      }),
    );
  }

  // null when nothing is saved for this query, or the file cannot be read:
  // then the screen shows the honest offline view.
  Future<List<Show>?> read(String query) async {
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      final json =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      if (json['query'] != query) return null;
      return [
        for (final show in json['items'] as List)
          Show.fromJson(show as Map<String, dynamic>),
      ];
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
