import 'package:equatable/equatable.dart';

class CityModel extends Equatable {
  final int id;
  final String city;
  final int stateId;

  const CityModel({
    required this.id,
    required this.city,
    required this.stateId,
  });

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: json['id'] ?? 0,
      city: json['city'] ?? '',
      stateId: json['stateId'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "city": city,
      "stateId": stateId,
    };
  }

  CityModel copyWith({
    int? id,
    String? city,
    int? stateId,
  }) {
    return CityModel(
      id: id ?? this.id,
      city: city ?? this.city,
      stateId: stateId ?? this.stateId,
    );
  }

  @override
  List<Object?> get props => [id, city, stateId];
}

