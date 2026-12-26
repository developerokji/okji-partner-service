// import 'package:equatable/equatable.dart';
//
// class ProfileModel extends Equatable {
//   final int id;
//   final String name;
//   final String mail;
//   final String avatar;
//   final String phone;
//
//   const ProfileModel({
//     required this.id,
//     required this.name,
//     required this.mail,
//     required this.avatar,
//     required this.phone,
//   });
//
//   factory ProfileModel.fromJson(Map<String, dynamic> json) {
//     return ProfileModel(
//       id: json['id'] ?? 0,
//       name: json['name'] ?? '',
//       mail: json['email'] ?? '',
//       avatar: json['avatar'] ?? '',
//       phone: json['phone'] ?? '',
//     );
//   }
//
//   factory ProfileModel.object() {
//     return ProfileModel(id: 0, name: '', mail: '', avatar: '', phone: '');
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       "id": id,
//       "name": name,
//       "mail": mail,
//       "avatar": avatar,
//       "phone": phone,
//     };
//   }
//
//   ProfileModel copyWith({
//     int? id,
//     String? name,
//     String? mail,
//     String? avatar,
//     String? phone,
//   }) {
//     return ProfileModel(
//       id: id ?? this.id,
//       name: name ?? this.name,
//       mail: mail ?? this.mail,
//       avatar: avatar ?? this.avatar,
//       phone: phone ?? this.phone,
//     );
//   }
//
//   @override
//   List<Object?> get props => [id, name, mail, avatar, phone];
// }

import 'package:equatable/equatable.dart';

class ProfileModel extends Equatable {
  final int id;
  final String name;
  final String mail;
  final String phone;
  final int categoryId;
  final String accountStatus;
  final String onboardingStatus;
  final String createdAt;
  final String role;
  final String avatar;
  final String categoryName;
  final String subscriptionStatus;
  final bool hasActivePlan;

  const ProfileModel({
    required this.id,
    required this.name,
    required this.mail,
    required this.phone,
    required this.categoryId,
    required this.accountStatus,
    required this.onboardingStatus,
    required this.createdAt,
    required this.role,
    required this.avatar,
    required this.categoryName,
    this.subscriptionStatus = '',
    this.hasActivePlan = false,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    String catName = '';
    if (json['categoryName'] != null &&
        json['categoryName'].toString().isNotEmpty) {
      catName = json['categoryName'].toString();
    } else if (json['category'] != null) {
      if (json['category'] is Map) {
        catName = json['category']['name'] ?? json['category']['title'] ?? '';
      } else if (json['category'] is String) {
        catName = json['category'];
      }
    } else if (json['serviceName'] != null) {
      catName = json['serviceName'].toString();
    }

    return ProfileModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      mail: json['email'] ?? '',
      phone: json['phone'] ?? '',
      categoryId: json['categoryId'] ?? 0,
      accountStatus: json['accountStatus'] ?? '',
      onboardingStatus: json['onboardingStatus'] ?? '',
      createdAt: json['createdAt'] ?? '',
      role: json['role'] ?? '',
      avatar: json['avatar'] ?? '',
      categoryName: catName,
      subscriptionStatus: json['subscriptionStatus']?.toString() ?? '',
      hasActivePlan: json['hasActivePlan'] == true,
    );
  }

  factory ProfileModel.object() {
    return const ProfileModel(
      id: 0,
      name: '',
      mail: '',
      phone: '',
      categoryId: 0,
      accountStatus: '',
      onboardingStatus: '',
      createdAt: '',
      role: '',
      avatar: '',
      categoryName: '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': mail,
      'phone': phone,
      'categoryId': categoryId,
      'accountStatus': accountStatus,
      'onboardingStatus': onboardingStatus,
      'createdAt': createdAt,
      'role': role,
      'avatar': avatar,
      'categoryName': categoryName,
    };
  }

  ProfileModel copyWith({
    int? id,
    String? name,
    String? mail,
    String? phone,
    int? categoryId,
    String? accountStatus,
    String? onboardingStatus,
    String? createdAt,
    String? role,
    String? avatar,
    String? categoryName,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      mail: mail ?? this.mail,
      phone: phone ?? this.phone,
      categoryId: categoryId ?? this.categoryId,
      accountStatus: accountStatus ?? this.accountStatus,
      onboardingStatus: onboardingStatus ?? this.onboardingStatus,
      createdAt: createdAt ?? this.createdAt,
      role: role ?? this.role,
      avatar: avatar ?? this.avatar,
      categoryName: categoryName ?? this.categoryName,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    mail,
    phone,
    categoryId,
    accountStatus,
    onboardingStatus,
    createdAt,
    role,
    avatar,
    categoryName,
  ];
}

