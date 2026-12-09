import '../../core/api/json_field.dart';

class ShowImage {
  const ShowImage({required this.medium, required this.original});

  factory ShowImage.fromJson(Map<String, dynamic> json) => ShowImage(
    medium: readField(json, 'medium', (v) => v as String),
    original: readField(json, 'original', (v) => v as String),
  );

  final String medium;
  final String original;

  Map<String, dynamic> toJson() => {'medium': medium, 'original': original};

  ShowImage copyWith({String? medium, String? original}) => ShowImage(
    medium: medium ?? this.medium,
    original: original ?? this.original,
  );
}
