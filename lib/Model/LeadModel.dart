import 'package:equatable/equatable.dart';

class LeadModel extends Equatable {
  final int id;
  final int cartId;
  final String orderId;

  final int clientId;
  final String customerName;
  final String clientPhone;
  final String clientEmail;

  final int? acceptedPartnerId;
  final String? acceptedPartnerName;
  final String? acceptedPartnerPhone;
  final String? acceptedAt;

  final String date;
  final String time;

  final int locationId;
  final String? pincode;

  final double subTotal;
  final double visitingFee;
  final double platformFee;
  final double amount;

  final String workStatus;
  final String customerPayment;
  final String partnerPayment;

  final String? cancellationReason;
  final String? cancelledBy;
  final String? cancelledAt;

  final String? secondaryName;
  final String? fullAddress;
  final String? serviceName;
  final String? partnerLeadStatus;
  final String? latitude;
  final String? longitude;

  final String? createdAt;
  final bool canViewReceipt;

  const LeadModel({
    required this.id,
    required this.cartId,
    required this.orderId,
    required this.clientId,
    required this.customerName,
    required this.clientPhone,
    required this.clientEmail,
    required this.acceptedPartnerId,
    required this.acceptedPartnerName,
    required this.acceptedPartnerPhone,
    required this.acceptedAt,
    required this.date,
    required this.time,
    required this.locationId,
    required this.pincode,
    required this.subTotal,
    required this.visitingFee,
    required this.platformFee,
    required this.amount,
    required this.workStatus,
    required this.customerPayment,
    required this.partnerPayment,
    required this.cancellationReason,
    required this.cancelledBy,
    required this.cancelledAt,
    required this.secondaryName,
    required this.fullAddress,
    this.serviceName,
    this.partnerLeadStatus,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    this.canViewReceipt = true,
  });

  factory LeadModel.fromJson(Map<String, dynamic> json) {
    return LeadModel(
      id: (json['id'] as num?)?.toInt() ?? 0,

      cartId: (json['cartId'] as num?)?.toInt() ?? 0,

      orderId:
          json['bookingOrderId']?.toString() ??
          json['orderId']?.toString() ??
          '',

      clientId: (json['clientId'] as num?)?.toInt() ?? 0,

      customerName: json['clientName']?.toString() ?? '',

      clientPhone: json['clientPhone']?.toString() ?? '',

      clientEmail: json['clientEmail']?.toString() ?? '',

      acceptedPartnerId: (json['acceptedPartnerId'] as num?)?.toInt(),

      acceptedPartnerName: json['acceptedPartnerName']?.toString(),

      acceptedPartnerPhone: json['acceptedPartnerPhone']?.toString(),

      acceptedAt: json['acceptedAt']?.toString(),

      date: json['workDate']?.toString() ?? '',

      time: json['workTime']?.toString() ?? '',

      locationId: (json['locationId'] as num?)?.toInt() ?? 0,

      pincode: json['pincode']?.toString(),

      subTotal: _toDouble(json['subTotal']),

      visitingFee: _toDouble(json['visitingFee']),

      platformFee: _toDouble(json['platformFee']),

      amount: _toDouble(json['total']),

      workStatus: json['workStatus']?.toString() ?? '',

      customerPayment: json['customerPayment']?.toString() ?? '',

      partnerPayment: json['partnerPayment']?.toString() ?? '',

      cancellationReason: json['cancellationReason']?.toString(),

      cancelledBy: json['cancelledBy']?.toString(),

      cancelledAt: json['cancelledAt']?.toString(),

      secondaryName: json['secondaryName']?.toString(),

      fullAddress: json['fullAddress']?.toString(),

      serviceName: json['serviceName']?.toString(),

      partnerLeadStatus: json['partnerLeadStatus']?.toString(),

      latitude: json['latitude']?.toString(),

      longitude: json['longitude']?.toString(),

      createdAt: json['createdAt']?.toString(),

      canViewReceipt: json['canViewReceipt'] != false,
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) {
      return 0.0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString()) ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "cartId": cartId,
      "bookingOrderId": orderId,
      "clientId": clientId,
      "clientName": customerName,
      "clientPhone": clientPhone,
      "clientEmail": clientEmail,
      "acceptedPartnerId": acceptedPartnerId,
      "acceptedPartnerName": acceptedPartnerName,
      "acceptedPartnerPhone": acceptedPartnerPhone,
      "acceptedAt": acceptedAt,
      "workDate": date,
      "workTime": time,
      "locationId": locationId,
      "pincode": pincode,
      "subTotal": subTotal,
      "visitingFee": visitingFee,
      "platformFee": platformFee,
      "total": amount,
      "workStatus": workStatus,
      "customerPayment": customerPayment,
      "partnerPayment": partnerPayment,
      "cancellationReason": cancellationReason,
      "cancelledBy": cancelledBy,
      "cancelledAt": cancelledAt,
      "secondaryName": secondaryName,
      "fullAddress": fullAddress,
      "latitude": latitude,
      "longitude": longitude,
      "createdAt": createdAt,
    };
  }

  LeadModel copyWith({
    int? id,
    int? cartId,
    String? orderId,
    int? clientId,
    String? customerName,
    String? clientPhone,
    String? clientEmail,
    int? acceptedPartnerId,
    String? acceptedPartnerName,
    String? acceptedPartnerPhone,
    String? acceptedAt,
    String? date,
    String? time,
    int? locationId,
    String? pincode,
    double? subTotal,
    double? visitingFee,
    double? platformFee,
    double? amount,
    String? workStatus,
    String? customerPayment,
    String? partnerPayment,
    String? cancellationReason,
    String? cancelledBy,
    String? cancelledAt,
    String? secondaryName,
    String? fullAddress,
    String? latitude,
    String? longitude,
    String? createdAt,
  }) {
    return LeadModel(
      id: id ?? this.id,
      cartId: cartId ?? this.cartId,
      orderId: orderId ?? this.orderId,
      clientId: clientId ?? this.clientId,
      customerName: customerName ?? this.customerName,
      clientPhone: clientPhone ?? this.clientPhone,
      clientEmail: clientEmail ?? this.clientEmail,
      acceptedPartnerId: acceptedPartnerId ?? this.acceptedPartnerId,
      acceptedPartnerName: acceptedPartnerName ?? this.acceptedPartnerName,
      acceptedPartnerPhone: acceptedPartnerPhone ?? this.acceptedPartnerPhone,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      date: date ?? this.date,
      time: time ?? this.time,
      locationId: locationId ?? this.locationId,
      pincode: pincode ?? this.pincode,
      subTotal: subTotal ?? this.subTotal,
      visitingFee: visitingFee ?? this.visitingFee,
      platformFee: platformFee ?? this.platformFee,
      amount: amount ?? this.amount,
      workStatus: workStatus ?? this.workStatus,
      customerPayment: customerPayment ?? this.customerPayment,
      partnerPayment: partnerPayment ?? this.partnerPayment,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      cancelledBy: cancelledBy ?? this.cancelledBy,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      secondaryName: secondaryName ?? this.secondaryName,
      fullAddress: fullAddress ?? this.fullAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    cartId,
    orderId,
    clientId,
    customerName,
    clientPhone,
    clientEmail,
    acceptedPartnerId,
    acceptedPartnerName,
    acceptedPartnerPhone,
    acceptedAt,
    date,
    time,
    locationId,
    pincode,
    subTotal,
    visitingFee,
    platformFee,
    amount,
    workStatus,
    customerPayment,
    partnerPayment,
    cancellationReason,
    cancelledBy,
    cancelledAt,
    secondaryName,
    fullAddress,
    latitude,
    longitude,
    createdAt,
  ];
}
