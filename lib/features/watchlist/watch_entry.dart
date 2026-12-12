import 'watch_status.dart';
import '../../core/api/json_field.dart';

// R13: one entry of the user's watchlist (MockAPI `watchlist` resource).
// Made by: HttpWatchlistRepository (fromJson), EntryFormScreen,
// AddToWatchlistButton. Shown by: WatchlistScreen, EntryFormScreen.
class WatchEntry {
  const WatchEntry({
    required this.id,
    required this.showId,
    required this.showName,
    required this.status,
    required this.season,
    required this.episode,
    required this.startedAt,
    required this.note,
    this.posterUrl,
    this.totalEpisodes,
    this.rating,
    this.finishedAt,
  });

  // Casts that fail throw TypeError, an unknown status throws ArgumentError;
  // the repository turns both into BadResponseException('watchlist.<field>: …')
  // (R15). No `!` here (R14).
  factory WatchEntry.fromJson(Map<String, dynamic> json) {
    // readField: a failure names its field (F10), e.g. "season".
    return WatchEntry(
      id: readField(json, 'id', (v) => v as String),
      showId: readField(json, 'showId', (v) => (v as num).toInt()),
      showName: readField(json, 'showName', (v) => v as String),
      posterUrl: readField(json, 'posterUrl', (v) => v as String?),
      status: readField(
        json,
        'status',
        (v) => WatchStatus.values.byName(v as String),
      ),
      season: readField(json, 'season', (v) => (v as num).toInt()),
      episode: readField(json, 'episode', (v) => (v as num).toInt()),
      totalEpisodes: readField(
        json,
        'totalEpisodes',
        (v) => (v as num?)?.toInt(),
      ),
      rating: readField(json, 'rating', (v) => (v as num?)?.toInt()),
      startedAt: readField(
        json,
        'startedAt',
        (v) => DateTime.parse(v as String),
      ),
      finishedAt: readField(
        json,
        'finishedAt',
        (v) => v == null ? null : DateTime.parse(v as String),
      ),
      note: readField(json, 'note', (v) => v as String),
    );
  }

  final String id; // MockAPI generates it as a string
  final int showId; // TVMaze show id
  final String showName;
  final String? posterUrl;
  final WatchStatus status;
  final int season; // >= 1
  final int episode; // >= 0
  final int? totalEpisodes;
  final int? rating; // 1..10
  final DateTime startedAt;
  final DateTime? finishedAt;
  final String note; // may be ""

  // R16: derived values live on the model, never in build().
  double? get progress {
    final total = totalEpisodes;
    if (total == null || total == 0) return null;
    return episode / total;
  }

  bool get isFinished => status == WatchStatus.completed;

  // Episodes screen: is this episode at or before the saved progress?
  bool hasWatched(int season, int number) =>
      season < this.season || (season == this.season && number <= episode);

  Map<String, dynamic> toJson() => {
    'id': id,
    'showId': showId,
    'showName': showName,
    'posterUrl': posterUrl,
    'status': status.name,
    'season': season,
    'episode': episode,
    'totalEpisodes': totalEpisodes,
    'rating': rating,
    'startedAt': startedAt.toIso8601String(),
    'finishedAt': finishedAt?.toIso8601String(),
    'note': note,
  };

  // Note: `?? this.x` cannot set a nullable field back to null; the form
  // builds a new WatchEntry when it clears finishedAt / rating / totalEpisodes.
  WatchEntry copyWith({
    String? id,
    int? showId,
    String? showName,
    String? posterUrl,
    WatchStatus? status,
    int? season,
    int? episode,
    int? totalEpisodes,
    int? rating,
    DateTime? startedAt,
    DateTime? finishedAt,
    String? note,
  }) => WatchEntry(
    id: id ?? this.id,
    showId: showId ?? this.showId,
    showName: showName ?? this.showName,
    posterUrl: posterUrl ?? this.posterUrl,
    status: status ?? this.status,
    season: season ?? this.season,
    episode: episode ?? this.episode,
    totalEpisodes: totalEpisodes ?? this.totalEpisodes,
    rating: rating ?? this.rating,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt ?? this.finishedAt,
    note: note ?? this.note,
  );
}
