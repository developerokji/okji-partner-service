import 'package:equatable/equatable.dart';

class SubscriptionOptionModel extends Equatable {
  final List<SubscriptionPackageModel> items;
  final SubscriptionMetaModel meta;
  final ActiveSubscriptionModel? subscription;

  const SubscriptionOptionModel({
    required this.items,
    required this.meta,
    required this.subscription,
  });

  factory SubscriptionOptionModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return SubscriptionOptionModel(
      items: (data['items'] as List? ?? [])
          .map(
            (e) => SubscriptionPackageModel.fromJson(
              e is Map<String, dynamic> ? e : {},
            ),
          )
          .toList(),
      meta: SubscriptionMetaModel.fromJson(
        data['meta'] is Map<String, dynamic>
            ? data['meta'] as Map<String, dynamic>
            : {},
      ),
      subscription:
          data['subscription'] != null &&
              data['subscription'] is Map<String, dynamic>
          ? ActiveSubscriptionModel.fromJson(
              data['subscription'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'items': items.map((e) => e.toJson()).toList(),
      'meta': meta.toJson(),
      'subscription': subscription?.toJson(),
    };
  }

  SubscriptionOptionModel copyWith({
    List<SubscriptionPackageModel>? items,
    SubscriptionMetaModel? meta,
    ActiveSubscriptionModel? subscription,
  }) {
    return SubscriptionOptionModel(
      items: items ?? this.items,
      meta: meta ?? this.meta,
      subscription: subscription ?? this.subscription,
    );
  }

  @override
  List<Object?> get props => [items, meta, subscription];
}

class SubscriptionPackageModel extends Equatable {
  final int id;
  final int categoryId;
  final String categoryName;
  final String packageName;
  final double packagePrice;
  final int noOfLead;
  final int leadCountIn;
  final String leadIn;
  final String status;
  final String createdAt;

  const SubscriptionPackageModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.packageName,
    required this.packagePrice,
    required this.noOfLead,
    required this.leadCountIn,
    required this.leadIn,
    required this.status,
    required this.createdAt,
  });

  factory SubscriptionPackageModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionPackageModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      categoryId: (json['categoryId'] as num?)?.toInt() ?? 0,
      categoryName: json['categoryName']?.toString() ?? '',
      packageName: json['packageName']?.toString() ?? '',
      packagePrice: (json['packagePrice'] as num?)?.toDouble() ?? 0.0,
      noOfLead: (json['noOfLead'] as num?)?.toInt() ?? 0,
      leadCountIn: (json['leadCountIn'] as num?)?.toInt( ) ?? 0,
      leadIn: json['leadIn']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'packageName': packageName,
      'packagePrice': packagePrice,
      'noOfLead': noOfLead,
      'leadCountIn': leadCountIn,
      'leadIn': leadIn,
      'status': status,
      'createdAt': createdAt,
    };
  }

  SubscriptionPackageModel copyWith({
    int? id,
    int? categoryId,
    String? categoryName,
    String? packageName,
    double? packagePrice,
    int? noOfLead,
    int? leadCountIn,
    String? leadIn,
    String? status,
    String? createdAt,
  }) {
    return SubscriptionPackageModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      packageName: packageName ?? this.packageName,
      packagePrice: packagePrice ?? this.packagePrice,
      noOfLead: noOfLead ?? this.noOfLead,
      leadCountIn: leadCountIn ?? this.leadCountIn,
      leadIn: leadIn ?? this.leadIn,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    categoryId,
    categoryName,
    packageName,
    packagePrice,
    noOfLead,
    leadCountIn,
    leadIn,
    status,
    createdAt,
  ];
}

class SubscriptionMetaModel extends Equatable {
  final int totalItems;
  final int currentPage;
  final int totalPages;
  final int itemsPerPage;

  const SubscriptionMetaModel({
    required this.totalItems,
    required this.currentPage,
    required this.totalPages,
    required this.itemsPerPage,
  });

  factory SubscriptionMetaModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionMetaModel(
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
      currentPage: (json['currentPage'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      itemsPerPage: (json['itemsPerPage'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalItems': totalItems,
      'currentPage': currentPage,
      'totalPages': totalPages,
      'itemsPerPage': itemsPerPage,
    };
  }

  SubscriptionMetaModel copyWith({
    int? totalItems,
    int? currentPage,
    int? totalPages,
    int? itemsPerPage,
  }) {
    return SubscriptionMetaModel(
      totalItems: totalItems ?? this.totalItems,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      itemsPerPage: itemsPerPage ?? this.itemsPerPage,
    );
  }

  @override
  List<Object?> get props => [
    totalItems,
    currentPage,
    totalPages,
    itemsPerPage,
  ];
}

class ActiveSubscriptionModel extends Equatable {
  final bool hasActivePlan;
  final String status;
  final String message;
  final int subscriptionId;
  final int packageId;
  final String planStartDate;
  final String planEndDate;
  final int daysUntilExpiry;
  final bool expiringSoon;

  const ActiveSubscriptionModel({
    required this.hasActivePlan,
    required this.status,
    required this.message,
    required this.subscriptionId,
    required this.packageId,
    required this.planStartDate,
    required this.planEndDate,
    required this.daysUntilExpiry,
    required this.expiringSoon,
  });

  factory ActiveSubscriptionModel.fromJson(Map<String, dynamic> json) {
    return ActiveSubscriptionModel(
      hasActivePlan: json['hasActivePlan'] ?? false,
      status: json['status']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      subscriptionId: (json['subscriptionId'] as num?)?.toInt() ?? 0,
      packageId: (json['packageId'] as num?)?.toInt() ?? 0,
      planStartDate: json['planStartDate']?.toString() ?? '',
      planEndDate: json['planEndDate']?.toString() ?? '',
      daysUntilExpiry: (json['daysUntilExpiry'] as num?)?.toInt() ?? 0,
      expiringSoon: json['expiringSoon'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hasActivePlan': hasActivePlan,
      'status': status,
      'message': message,
      'subscriptionId': subscriptionId,
      'packageId': packageId,
      'planStartDate': planStartDate,
      'planEndDate': planEndDate,
      'daysUntilExpiry': daysUntilExpiry,
      'expiringSoon': expiringSoon,
    };
  }

  ActiveSubscriptionModel copyWith({
    bool? hasActivePlan,
    String? status,
    String? message,
    int? subscriptionId,
    int? packageId,
    String? planStartDate,
    String? planEndDate,
    int? daysUntilExpiry,
    bool? expiringSoon,
  }) {
    return ActiveSubscriptionModel(
      hasActivePlan: hasActivePlan ?? this.hasActivePlan,
      status: status ?? this.status,
      message: message ?? this.message,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      packageId: packageId ?? this.packageId,
      planStartDate: planStartDate ?? this.planStartDate,
      planEndDate: planEndDate ?? this.planEndDate,
      daysUntilExpiry: daysUntilExpiry ?? this.daysUntilExpiry,
      expiringSoon: expiringSoon ?? this.expiringSoon,
    );
  }

  @override
  List<Object?> get props => [
    hasActivePlan,
    status,
    message,
    subscriptionId,
    packageId,
    planStartDate,
    planEndDate,
    daysUntilExpiry,
    expiringSoon,
  ];
}

// Alias for convenience
typedef SubscriptionOption = SubscriptionOptionModel;
