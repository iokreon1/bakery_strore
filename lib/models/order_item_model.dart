import 'package:roti_q/models/menu_model.dart';
import 'package:roti_q/models/order_model.dart';

class OrderItemModel {
  final int? id;
  final OrderModel? order;
  final MenuModel? menu;
  final int quantity;
  final DateTime? createdAt;

  OrderItemModel({
    this.id,
    this.order,
    this.menu,
    required this.quantity,
    this.createdAt,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] as int?,
      order: json['order'] != null ? OrderModel.fromJson(json['order']) : null,
      menu: json['menu'] != null ? MenuModel.fromJson(json['menu']) : null,
      quantity: json['quantity'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'order_id': order?.id,
      'menu_id': menu?.id,
      'quantity': quantity,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }
}
