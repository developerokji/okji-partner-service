import 'package:equatable/equatable.dart';

class CategoryModel extends Equatable {
  final int id;
  final String name;
  final String imagePath;
  final String status;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.status,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      imagePath: json['imagePath'] ?? '',
      status: json['status'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {"id": id, "name": name, "imagePath": imagePath, "status": status};
  }

  CategoryModel copyWith({
    int? id,
    String? name,
    String? category,
    String? imagePath,
    String? status,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [id, name, imagePath, status];
}

