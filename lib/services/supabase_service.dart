import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:roti_q/models/cart_model.dart';
import 'package:roti_q/models/menu_model.dart';
import 'package:roti_q/models/order_item_model.dart';
import 'package:roti_q/models/order_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static Future<List<MenuModel>> fetchMenus() async {
    try {
      final List<dynamic> response = await Supabase.instance.client.from('menus').select();

      final menus = response.map(
        (e) {
          return MenuModel.fromJson(e);
        },
      ).toList();

      return menus;
    } catch (e) {
      debugPrint('Error loading menu items: $e');
      rethrow;
    }
  }

  static Future<MenuModel> fetchMenuById({
    required int id,
  }) async {
    try {
      final response = await Supabase.instance.client.from('menus').select().eq('id', id).single();

      final menu = MenuModel.fromJson(response);

      return menu;
    } catch (e) {
      debugPrint('Error loading menu item by id: $e');
      rethrow;
    }
  }

  static RealtimeChannel listenToCarts(
    Function(PostgresChangePayload payload) callback,
  ) {
    final channel = Supabase.instance.client.realtime
        .channel('public:carts')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'carts',
          callback: callback,
        )
        .subscribe();

    return channel;
  }

  static Future<void> fetchAndBroadcastCarts(
    StreamController<List<CartModel>> controller,
  ) async {
    try {
      final response = await Supabase.instance.client
          .from('carts')
          .select(
            '*, menu:menu_id(*)',
          );

      log(
        'Fetched carts: $response',
        name: 'SupabaseService.fetchAndBroadcastCarts',
      );

      final carts = (response as List<dynamic>).map((e) {
        return CartModel.fromJson(e);
      }).toList();

      controller.add(carts);
    } catch (e) {
      debugPrint('Error fetching carts: $e');
      controller.addError(e);
    }
  }

  /// Function to add a cart item
  /// Checks if the item exists. If so, increments quantity. If not, inserts a new item.
  static Future<void> addCartItem(CartModel cart) async {
    try {
      /// Check if the cart item already exists in the database
      final existingCartItemResponse = await Supabase.instance.client
          .from('carts')
          .select(
            '*, menu:menu_id(*)',
          )
          .eq('menu_id', cart.menu.id)
          .maybeSingle();

      if (existingCartItemResponse != null) {
        /// If the item exists, we will increase the quantity
        final existingCart = CartModel.fromJson(existingCartItemResponse);
        final newQuantity = (existingCart.quantity ?? 0) + 1;
        await Supabase.instance.client
            .from('carts')
            .update({
              'quantity': newQuantity,
            })
            .eq(
              'id',
              existingCart.id!,
            );

        log('Cart item quantity increased for menu_id: ${cart.menu.id}', name: 'SupabaseService.addCartItem');
      } else {
        /// If the item does not exist, insert a new cart item
        /// We set the quantity to 1 by default
        await Supabase.instance.client
            .from('carts')
            .insert(
              cart.copyWith(quantity: 1).toJson(),
            );
        log('New cart item added: ${cart.toJson()}', name: 'SupabaseService.addCartItem');
      }
    } catch (e) {
      debugPrint('Error adding cart item: $e');
      rethrow;
    }
  }

  /// Function to remove a cart item by its ID
  /// If the item exists, it will decrease the quantity
  /// If the quantity reaches zero, it will delete the item
  static Future<void> removeCartItem(CartModel cart) async {
    try {
      if (cart.quantity != null && cart.quantity! > 1) {
        await Supabase.instance.client
            .from('carts')
            .upsert(
              cart.copyWith(
                quantity: cart.quantity! - 1,
              ),
            );

        log(
          'Cart item quantity decreased: ${cart.toJson()}',
          name: 'SupabaseService.removeCartItem',
        );
      } else {
        await Supabase.instance.client
            .from('carts')
            .delete()
            .eq(
              'id',
              cart.id!,
            );

        log(
          'Cart item removed: $cart',
          name: 'SupabaseService.removeCartItem',
        );
      }
    } catch (e) {
      debugPrint('Error removing cart item: $e');
      rethrow;
    }
  }

  static Future<void> addOrder({
    required String customerName,
    required String customerAddress,
    required String customerPhone,
    required LatLng customerPosition,
    required List<CartModel> carts,
  }) async {
    try {
      /// 1. Create a new order on the 'orders' table
      final order = OrderModel(
        orderCode: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
        customerName: customerName,
        customerAddress: customerAddress,
        customerPhone: customerPhone,
        customerPositionLatitude: customerPosition.latitude,
        customerPositionLongitude: customerPosition.longitude,
        createdAt: DateTime.now(),
      );

      final newOrder = await Supabase.instance.client
          .from('orders')
          .insert(
            order.toJson(),
          )
          .select()
          .single();

      /// 2. Add each cart item to the order on the 'order_items' table
      final List<OrderItemModel> orderItems = carts.map(
        (cart) {
          return OrderItemModel(
            order: OrderModel.fromJson(newOrder),
            menu: cart.menu,
            quantity: cart.quantity!,
          );
        },
      ).toList();

      final orderItemsJson = orderItems.map((item) => item.toJson()).toList();
      await Supabase.instance.client.from('order_items').insert(orderItemsJson);

      log(
        'Order placed successfully with order code: ${order.orderCode}',
        name: 'SupabaseService.addOrder',
      );
    } catch (e) {
      debugPrint('Error adding order: $e');
      rethrow;
    }
  }

  static Future<List<OrderModel>> fetchOrders() async {
    try {
      final response = await Supabase.instance.client
          .from('orders')
          .select(
            '*, order_items:order_items(*, menu:menu_id(*))',
          )
          .order('created_at', ascending: false);

      log(
        'Fetched orders: $response',
        name: 'SupabaseService.fetchOrders',
      );

      final orders = (response as List<dynamic>).map((e) {
        return OrderModel.fromJson(e);
      }).toList();

      return orders;
    } catch (e) {
      debugPrint('Error fetching orders: $e');
      rethrow;
    }
  }
}
