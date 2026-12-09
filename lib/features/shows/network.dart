import 'country.dart';
import '../../core/api/json_field.dart';

class Network {
  const Network({required this.id, required this.name, this.country});

  factory Network.fromJson(Map<String, dynamic> json) {
    return Network(
      id: readField(json, 'id', (v) => (v as num).toInt()),
      name: readField(json, 'name', (v) => v as String),
      // Nested twice: Show → Network → Country, each with its own fromJson.
      country: readField(json, 'country', (v) {
        if (v == null) return null;
        return Country.fromJson(v as Map<String, dynamic>);
      }),
    );
  }

  final int id;
  final String name;
  final Country? country;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'country': country?.toJson(),
  };

  Network copyWith({int? id, String? name, Country? country}) => Network(
    id: id ?? this.id,
    name: name ?? this.name,
    country: country ?? this.country,
  );
}
