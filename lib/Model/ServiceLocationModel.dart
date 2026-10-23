import 'package:equatable/equatable.dart';

class ServiceLocationModel extends Equatable {
  final int id;
  final int cityId;
  final String localityName;
  final String stateName;
  final String city;
  final String createdAt;
  final int stateId;

  const ServiceLocationModel({
    required this.id,
    required this.cityId,
    required this.localityName,
    required this.stateName,
    required this.city,
    required this.createdAt,
    required this.stateId,
  });

  factory ServiceLocationModel.fromJson(Map<String, dynamic> json) {
    return ServiceLocationModel(
      id: json['id'] ?? 0,
      cityId: json['cityId'] ?? 0,
      localityName: json['localityName']?.toString() ?? '',
      stateName: json['stateName']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      stateId: json['stateId'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "cityId": cityId,
      "localityName": localityName,
      "stateName": stateName,
      "city": city,
      "createdAt": createdAt,
      "stateId": stateId,
    };
  }

  ServiceLocationModel copyWith({
    int? id,
    int? cityId,
    String? localityName,
    String? stateName,
    String? city,
    String? createdAt,
    int? stateId,
  }) {
    return ServiceLocationModel(
      id: id ?? this.id,
      cityId: cityId ?? this.cityId,
      localityName: localityName ?? this.localityName,
      stateName: stateName ?? this.stateName,
      city: city ?? this.city,
      createdAt: createdAt ?? this.createdAt,
      stateId: stateId ?? this.stateId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        cityId,
        localityName,
        stateName,
        city,
        createdAt,
        stateId,
      ];
}
