import 'package:roti_q/models/order_item_model.dart';

class OrderModel {
  final int? id;
  final String orderCode;
  final String customerName;
  final String customerAddress;
  final String customerPhone;
  final num customerPositionLatitude;
  final num customerPositionLongitude;
  final DateTime? createdAt;
  final List<OrderItemModel> orderItems;

  OrderModel({
    this.id,
    required this.orderCode,
    required this.customerName,
    required this.customerAddress,
    required this.customerPhone,
    required this.customerPositionLatitude,
    required this.customerPositionLongitude,
    this.createdAt,
    this.orderItems = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as int?,
      orderCode: json['order_code'] as String,
      customerName: json['customer_name'] as String,
      customerAddress: json['customer_address'] as String,
      customerPhone: json['customer_phone'] as String,
      customerPositionLatitude: json['customer_position_latitude'] as num,
      customerPositionLongitude: json['customer_position_longitude'] as num,
      createdAt: DateTime.parse(json['created_at'] as String),
      orderItems:
          (json['order_items'] as List<dynamic>?)
              ?.map((item) => OrderItemModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'order_code': orderCode,
      'customer_name': customerName,
      'customer_address': customerAddress,
      'customer_phone': customerPhone,
      'customer_position_latitude': customerPositionLatitude,
      'customer_position_longitude': customerPositionLongitude,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }
}
