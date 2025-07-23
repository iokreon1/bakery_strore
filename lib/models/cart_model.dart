import 'package:roti_q/models/menu_model.dart';

class CartModel {
  final int? id;
  final MenuModel menu;
  final int? quantity;
  final DateTime? createdAt;

  CartModel({
    this.id,
    required this.menu,
    this.quantity,
    this.createdAt,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      id: json['id'] as int,
      menu: MenuModel.fromJson(json['menu'] as Map<String, dynamic>),
      quantity: json['quantity'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'menu_id': menu.id,
      if (quantity != null) 'quantity': quantity,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  CartModel copyWith({
    int? id,
    MenuModel? menu,
    int? quantity,
    DateTime? createdAt,
  }) {
    return CartModel(
      id: id ?? this.id,
      menu: menu ?? this.menu,
      quantity: quantity ?? this.quantity,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
