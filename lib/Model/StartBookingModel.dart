import 'package:equatable/equatable.dart';

class StartBookingItemModel extends Equatable {
  final int id;
  final int bookingId;
  final int serviceId;
  final int qty;
  final double price;
  final String createdAt;
  final String updatedAt;
  final String serviceName;
  final String serviceImagePath;

  const StartBookingItemModel({
    required this.id,
    required this.bookingId,
    required this.serviceId,
    required this.qty,
    required this.price,
    required this.createdAt,
    required this.updatedAt,
    required this.serviceName,
    required this.serviceImagePath,
  });

  factory StartBookingItemModel.fromJson(Map<String, dynamic> json) {
    return StartBookingItemModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      bookingId: (json['bookingId'] as num?)?.toInt() ?? 0,
      serviceId: (json['serviceId'] as num?)?.toInt() ?? 0,
      qty: (json['qty'] as num?)?.toInt() ?? 0,
      price: _toDouble(json['price']),
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
      serviceName: json['serviceName']?.toString() ?? '',
      serviceImagePath: json['serviceImagePath']?.toString() ?? '',
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookingId': bookingId,
      'serviceId': serviceId,
      'qty': qty,
      'price': price,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'serviceName': serviceName,
      'serviceImagePath': serviceImagePath,
    };
  }

  StartBookingItemModel copyWith({
    int? id,
    int? bookingId,
    int? serviceId,
    int? qty,
    double? price,
    String? createdAt,
    String? updatedAt,
    String? serviceName,
    String? serviceImagePath,
  }) {
    return StartBookingItemModel(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      serviceId: serviceId ?? this.serviceId,
      qty: qty ?? this.qty,
      price: price ?? this.price,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serviceName: serviceName ?? this.serviceName,
      serviceImagePath: serviceImagePath ?? this.serviceImagePath,
    );
  }

  @override
  List<Object?> get props => [
    id,
    bookingId,
    serviceId,
    qty,
    price,
    createdAt,
    updatedAt,
    serviceName,
    serviceImagePath,
  ];
}

class StartBookingModel extends Equatable {
  final int id;
  final int cartId;
  final String bookingOrderId;
  final int clientId;
  final String clientName;
  final String clientPhone;
  final String clientEmail;
  final int? acceptedPartnerId;
  final String? acceptedPartnerName;
  final String? acceptedPartnerPhone;
  final String? acceptedAt;
  final String workDate;
  final String workTime;
  final int locationId;
  final String? pincode;
  final double subTotal;
  final double visitingFee;
  final double platformFee;
  final double total;
  final String workStatus;
  final String customerPayment;
  final String partnerPayment;
  final String? cancellationReason;
  final String? cancelledBy;
  final String? cancelledAt;
  final String? secondaryName;
  final String? fullAddress;
  final String? latitude;
  final String? serviceName;
  final String? longitude;
  final String? createdAt;
  final List<StartBookingItemModel> items;

  const StartBookingModel({
    required this.id,
    required this.cartId,
    required this.bookingOrderId,
    required this.clientId,
    required this.clientName,
    required this.clientPhone,
    required this.clientEmail,
    required this.acceptedPartnerId,
    required this.acceptedPartnerName,
    required this.acceptedPartnerPhone,
    required this.acceptedAt,
    required this.workDate,
    required this.workTime,
    required this.locationId,
    required this.pincode,
    required this.subTotal,
    required this.visitingFee,
    required this.platformFee,
    required this.total,
    required this.workStatus,
    required this.customerPayment,
    required this.partnerPayment,
    required this.cancellationReason,
    required this.cancelledBy,
    required this.cancelledAt,
    required this.secondaryName,
    required this.fullAddress,
    required this.latitude,
    required this.serviceName,
    required this.longitude,
    required this.createdAt,
    required this.items,
  });

  factory StartBookingModel.fromJson(Map<String, dynamic> json) {
    return StartBookingModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      cartId: (json['cartId'] as num?)?.toInt() ?? 0,
      bookingOrderId: json['bookingOrderId']?.toString() ?? '',
      clientId: (json['clientId'] as num?)?.toInt() ?? 0,
      clientName: json['clientName']?.toString() ?? '',
      clientPhone: json['clientPhone']?.toString() ?? '',
      clientEmail: json['clientEmail']?.toString() ?? '',
      acceptedPartnerId: (json['acceptedPartnerId'] as num?)?.toInt(),
      acceptedPartnerName: json['acceptedPartnerName']?.toString(),
      acceptedPartnerPhone: json['acceptedPartnerPhone']?.toString(),
      acceptedAt: json['acceptedAt']?.toString(),
      workDate: json['workDate']?.toString() ?? '',
      workTime: json['workTime']?.toString() ?? '',
      locationId: (json['locationId'] as num?)?.toInt() ?? 0,
      pincode: json['pincode']?.toString(),
      subTotal: _toDouble(json['subTotal']),
      visitingFee: _toDouble(json['visitingFee']),
      platformFee: _toDouble(json['platformFee']),
      total: _toDouble(json['total']),
      workStatus: json['workStatus']?.toString() ?? '',
      customerPayment: json['customerPayment']?.toString() ?? '',
      partnerPayment: json['partnerPayment']?.toString() ?? '',
      cancellationReason: json['cancellationReason']?.toString(),
      cancelledBy: json['cancelledBy']?.toString(),
      cancelledAt: json['cancelledAt']?.toString(),
      secondaryName: json['secondaryName']?.toString(),
      fullAddress: json['fullAddress']?.toString(),
      latitude: json['latitude']?.toString(),
      serviceName: json['serviceName']?.toString(),
      longitude: json['longitude']?.toString(),
      createdAt: json['createdAt']?.toString(),
      items: (json['items'] as List? ?? [])
          .map((e) => StartBookingItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cartId': cartId,
      'bookingOrderId': bookingOrderId,
      'clientId': clientId,
      'clientName': clientName,
      'clientPhone': clientPhone,
      'clientEmail': clientEmail,
      'acceptedPartnerId': acceptedPartnerId,
      'acceptedPartnerName': acceptedPartnerName,
      'acceptedPartnerPhone': acceptedPartnerPhone,
      'acceptedAt': acceptedAt,
      'workDate': workDate,
      'workTime': workTime,
      'locationId': locationId,
      'pincode': pincode,
      'subTotal': subTotal,
      'visitingFee': visitingFee,
      'platformFee': platformFee,
      'total': total,
      'workStatus': workStatus,
      'customerPayment': customerPayment,
      'partnerPayment': partnerPayment,
      'cancellationReason': cancellationReason,
      'cancelledBy': cancelledBy,
      'cancelledAt': cancelledAt,
      'secondaryName': secondaryName,
      'fullAddress': fullAddress,
      'latitude': latitude,
      'serviceName': serviceName,
      'longitude': longitude,
      'createdAt': createdAt,
      'items': items.map((e) => e.toJson()).toList(),
    };
  }

  StartBookingModel copyWith({
    int? id,
    int? cartId,
    String? bookingOrderId,
    int? clientId,
    String? clientName,
    String? clientPhone,
    String? clientEmail,
    int? acceptedPartnerId,
    String? acceptedPartnerName,
    String? acceptedPartnerPhone,
    String? acceptedAt,
    String? workDate,
    String? workTime,
    int? locationId,
    String? pincode,
    double? subTotal,
    double? visitingFee,
    double? platformFee,
    double? total,
    String? workStatus,
    String? customerPayment,
    String? partnerPayment,
    String? cancellationReason,
    String? cancelledBy,
    String? cancelledAt,
    String? secondaryName,
    String? fullAddress,
    String? latitude,
    String? serviceName,
    String? longitude,
    String? createdAt,
    List<StartBookingItemModel>? items,
  }) {
    return StartBookingModel(
      id: id ?? this.id,
      cartId: cartId ?? this.cartId,
      bookingOrderId: bookingOrderId ?? this.bookingOrderId,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      clientPhone: clientPhone ?? this.clientPhone,
      clientEmail: clientEmail ?? this.clientEmail,
      acceptedPartnerId: acceptedPartnerId ?? this.acceptedPartnerId,
      acceptedPartnerName: acceptedPartnerName ?? this.acceptedPartnerName,
      acceptedPartnerPhone: acceptedPartnerPhone ?? this.acceptedPartnerPhone,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      workDate: workDate ?? this.workDate,
      workTime: workTime ?? this.workTime,
      locationId: locationId ?? this.locationId,
      pincode: pincode ?? this.pincode,
      subTotal: subTotal ?? this.subTotal,
      visitingFee: visitingFee ?? this.visitingFee,
      platformFee: platformFee ?? this.platformFee,
      total: total ?? this.total,
      workStatus: workStatus ?? this.workStatus,
      customerPayment: customerPayment ?? this.customerPayment,
      partnerPayment: partnerPayment ?? this.partnerPayment,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      cancelledBy: cancelledBy ?? this.cancelledBy,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      secondaryName: secondaryName ?? this.secondaryName,
      fullAddress: fullAddress ?? this.fullAddress,
      latitude: latitude ?? this.latitude,
      serviceName: serviceName ?? this.serviceName,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
    );
  }

  @override
  List<Object?> get props => [
    id,
    cartId,
    bookingOrderId,
    clientId,
    clientName,
    clientPhone,
    clientEmail,
    acceptedPartnerId,
    acceptedPartnerName,
    acceptedPartnerPhone,
    acceptedAt,
    workDate,
    workTime,
    locationId,
    pincode,
    subTotal,
    visitingFee,
    platformFee,
    total,
    workStatus,
    customerPayment,
    partnerPayment,
    cancellationReason,
    cancelledBy,
    cancelledAt,
    secondaryName,
    fullAddress,
    latitude,
    serviceName,
    longitude,
    createdAt,
    items,
  ];
}
