import 'network.dart';
import 'schedule.dart';
import 'show_image.dart';
import '../../core/api/json_field.dart';

// R13: one TV series from TVMaze. Nested: ShowImage, Network → Country,
// Schedule, each with its own fromJson.
// Made by: HttpShowsRepository / ShowsCache (fromJson), FakeShowsRepository.
// Shown by: ShowTile, ShowDetailScreen.
class Show {
  const Show({
    required this.id,
    required this.name,
    required this.genres,
    required this.schedule,
    required this.url,
    this.status,
    this.premiered,
    this.ended,
    this.rating,
    this.image,
    this.network,
    this.officialSite,
    this.summary,
  });

  // Casts that fail throw TypeError; the repository turns that into
  // BadResponseException('shows.<field>: …') (R15). No `!` here (R14).
  factory Show.fromJson(Map<String, dynamic> json) {
    // readField: a failure names its field, nested ones with a path (F10),
    // e.g. "network.country.code".
    return Show(
      id: readField(json, 'id', (v) => (v as num).toInt()),
      name: readField(json, 'name', (v) => v as String),
      genres: readField(
        json,
        'genres',
        (v) => [for (final genre in v as List) genre as String],
      ),
      status: readField(json, 'status', (v) => v as String?),
      premiered: readField(json, 'premiered', _date),
      ended: readField(json, 'ended', _date),
      rating: readField(json, 'rating', (v) {
        if (v == null) return null;
        final rating = v as Map<String, dynamic>;
        return readField(rating, 'average', (a) => (a as num?)?.toDouble());
      }),
      image: readField(json, 'image', (v) {
        if (v == null) return null;
        return ShowImage.fromJson(v as Map<String, dynamic>);
      }),
      network: readField(json, 'network', (v) {
        if (v == null) return null;
        return Network.fromJson(v as Map<String, dynamic>);
      }),
      schedule: readField(
        json,
        'schedule',
        (v) => Schedule.fromJson(v as Map<String, dynamic>),
      ),
      officialSite: readField(json, 'officialSite', (v) => v as String?),
      url: readField(json, 'url', (v) => v as String),
      summary: readField(json, 'summary', (v) => v as String?),
    );
  }

  final int id;
  final String name;
  final List<String> genres;
  final String? status;
  final DateTime? premiered;
  final DateTime? ended;
  final double? rating;
  final ShowImage? image;
  final Network? network;
  final Schedule schedule;
  final String? officialSite;
  final String url;
  final String? summary; // HTML from TVMaze; show plainSummary instead.

  // R16: derived values live on the model, never in build().
  String get plainSummary =>
      (summary ?? '').replaceAll(RegExp(r'<[^>]*>'), '').trim();

  bool get isRunning => ended == null;

  String get yearsLabel {
    final start = premiered;
    if (start == null) return '';
    return '${start.year}–${ended?.year ?? ''}';
  }

  // "2008–2013 · Drama, Crime": the second line in the list and on the detail.
  String get infoLine {
    final parts = [yearsLabel, genres.join(', ')];
    return parts.where((part) => part.isNotEmpty).join(' · ');
  }

  // "AMC · United States" (Show → Network → Country), or null when unknown.
  String? get networkLabel {
    final network = this.network;
    if (network == null) return null;
    final country = network.country;
    if (country == null) return network.name;
    return '${network.name} · ${country.name}';
  }

  // "Sunday 22:00", or null when TVMaze has no days.
  String? get scheduleLabel {
    if (schedule.days.isEmpty) return null;
    return '${schedule.days.join(', ')} ${schedule.time}'.trim();
  }

  // Same shape as TVMaze, so the cache can store toJson and read fromJson.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'genres': genres,
    'status': status,
    'premiered': premiered?.toIso8601String().split('T').first,
    'ended': ended?.toIso8601String().split('T').first,
    'rating': {'average': rating},
    'image': image?.toJson(),
    'network': network?.toJson(),
    'schedule': schedule.toJson(),
    'officialSite': officialSite,
    'url': url,
    'summary': summary,
  };

  Show copyWith({
    int? id,
    String? name,
    List<String>? genres,
    String? status,
    DateTime? premiered,
    DateTime? ended,
    double? rating,
    ShowImage? image,
    Network? network,
    Schedule? schedule,
    String? officialSite,
    String? url,
    String? summary,
  }) => Show(
    id: id ?? this.id,
    name: name ?? this.name,
    genres: genres ?? this.genres,
    status: status ?? this.status,
    premiered: premiered ?? this.premiered,
    ended: ended ?? this.ended,
    rating: rating ?? this.rating,
    image: image ?? this.image,
    network: network ?? this.network,
    schedule: schedule ?? this.schedule,
    officialSite: officialSite ?? this.officialSite,
    url: url ?? this.url,
    summary: summary ?? this.summary,
  );
}

// "2008-01-20" → DateTime; null stays null (premiered / ended).
DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);
