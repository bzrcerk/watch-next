// R13: one episode of a series, from TVMaze GET /shows/{id}/episodes.
// Made by: HttpEpisodesRepository (fromJson), FakeEpisodesRepository.
// Shown by: EpisodesScreen.
class Episode {
  const Episode({
    required this.id,
    required this.season,
    required this.name,
    this.number,
    this.airdate,
    this.runtime,
    this.rating,
    this.imageUrl,
    this.summary,
  });

  // Casts that fail throw TypeError; the repository turns that into
  // BadResponseException('episodes: …') (R15). No `!` here (R14).
  factory Episode.fromJson(Map<String, dynamic> json) {
    final airdate = json['airdate'] as String?;
    final rating = json['rating'] as Map<String, dynamic>?;
    final image = json['image'] as Map<String, dynamic>?;
    return Episode(
      id: (json['id'] as num).toInt(),
      season: (json['season'] as num).toInt(),
      name: json['name'] as String,
      number: (json['number'] as num?)?.toInt(), // null for specials
      // TVMaze sends "" for an episode without a date yet.
      airdate: airdate == null || airdate.isEmpty
          ? null
          : DateTime.parse(airdate),
      runtime: (json['runtime'] as num?)?.toInt(),
      rating: (rating?['average'] as num?)?.toDouble(),
      imageUrl: image?['medium'] as String?,
      summary: json['summary'] as String?,
    );
  }

  final int id;
  final int season;
  final String name;
  final int? number;
  final DateTime? airdate;
  final int? runtime; // minutes
  final double? rating;
  final String? imageUrl;
  final String? summary; // HTML from TVMaze; show plainSummary instead.

  // R16: derived values live on the model, never in build().
  // "S01E05"; a special without a number is "S01 Special".
  String get code {
    final s = 'S${season.toString().padLeft(2, '0')}';
    final number = this.number;
    if (number == null) return '$s Special';
    return '${s}E${number.toString().padLeft(2, '0')}';
  }

  String get plainSummary =>
      (summary ?? '').replaceAll(RegExp(r'<[^>]*>'), '').trim();

  // "2008-01-20 · 58 min", or "" when both are unknown.
  String get infoLine {
    final date = airdate?.toIso8601String().split('T').first;
    final minutes = runtime == null ? null : '$runtime min';
    return [date, minutes].whereType<String>().join(' · ');
  }

  // Same shape as TVMaze, so toJson → fromJson round-trips.
  Map<String, dynamic> toJson() => {
    'id': id,
    'season': season,
    'name': name,
    'number': number,
    'airdate': airdate?.toIso8601String().split('T').first ?? '',
    'runtime': runtime,
    'rating': {'average': rating},
    'image': imageUrl == null ? null : {'medium': imageUrl},
    'summary': summary,
  };

  Episode copyWith({
    int? id,
    int? season,
    String? name,
    int? number,
    DateTime? airdate,
    int? runtime,
    double? rating,
    String? imageUrl,
    String? summary,
  }) => Episode(
    id: id ?? this.id,
    season: season ?? this.season,
    name: name ?? this.name,
    number: number ?? this.number,
    airdate: airdate ?? this.airdate,
    runtime: runtime ?? this.runtime,
    rating: rating ?? this.rating,
    imageUrl: imageUrl ?? this.imageUrl,
    summary: summary ?? this.summary,
  );
}
