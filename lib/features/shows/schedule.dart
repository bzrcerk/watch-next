import '../../core/api/json_field.dart';

class Schedule {
  const Schedule({required this.time, required this.days});

  factory Schedule.fromJson(Map<String, dynamic> json) => Schedule(
    time: readField(json, 'time', (v) => v as String),
    // Each element is cast now, so a wrong type fails inside fromJson.
    days: readField(
      json,
      'days',
      (v) => [for (final day in v as List) day as String],
    ),
  );

  final String time;
  final List<String> days;

  Map<String, dynamic> toJson() => {'time': time, 'days': days};

  Schedule copyWith({String? time, List<String>? days}) =>
      Schedule(time: time ?? this.time, days: days ?? this.days);
}
