import 'dart:async';

import 'package:flutter/material.dart';
import 'package:roti_q/constants/app_colors.dart';
import 'package:roti_q/models/cart_model.dart';
import 'package:roti_q/pages/checkout_page.dart';
import 'package:roti_q/services/supabase_service.dart';
import 'package:roti_q/utils/text_formatter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late final SupabaseClient _client;
  RealtimeChannel? _cartChannel;
  late final StreamController<List<CartModel>> _cartController;

  @override
  void initState() {
    super.initState();
    _client = Supabase.instance.client;
    _cartController = StreamController<List<CartModel>>.broadcast();
    SupabaseService.fetchAndBroadcastCarts(_cartController);
    _streamCarts();
  }

  void _streamCarts() {
    _cartChannel = SupabaseService.listenToCarts(
      (PostgresChangePayload payload) {
        SupabaseService.fetchAndBroadcastCarts(
          _cartController,
        );
      },
    );
  }

  @override
  void dispose() {
    _cartController.close();
    _client.realtime.removeChannel(
      Supabase.instance.client.realtime.channel('public:carts'),
    );
    _cartChannel?.unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Cart',
          style: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.brown,
      ),
      body: StreamBuilder(
        stream: _cartController.stream,
        builder: (context, snapshot) {
          return ListView.builder(
            itemCount: snapshot.data?.length ?? 0,
            padding: const EdgeInsets.all(16.0),
            itemBuilder: (context, index) {
              final cartItem = snapshot.data![index];
              final isLastItem = index == snapshot.data!.length - 1;
              return Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      /// Image
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: Image.network(
                          _client.storage
                              .from('menus')
                              .getPublicUrl(
                                cartItem.menu.imagePath,
                              ),
                          width: 100.0,
                          height: 75.0,
                          fit: BoxFit.cover,
                        ),
                      ),

                      /// Gap
                      const SizedBox(
                        width: 16.0,
                      ),

                      /// Name & Price
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              cartItem.menu.name,
                              style: const TextStyle(
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              TextFormatter.toRupiah(cartItem.menu.price),
                              style: const TextStyle(
                                fontSize: 16.0,
                              ),
                            ),
                          ],
                        ),
                      ),

                      /// Quantity Control
                      Container(
                        constraints: const BoxConstraints(
                          minWidth: 90.0,
                        ),
                        padding: EdgeInsets.all(
                          2.0,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6.0),
                          border: Border.all(
                            color: AppColors.grey,
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          spacing: 2.0,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            /// Decrement Button
                            InkWell(
                              onTap: () async {
                                await SupabaseService.removeCartItem(cartItem);
                              },
                              borderRadius: BorderRadius.circular(6.0),
                              child: Ink(
                                width: 25.0,
                                height: 25.0,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6.0),
                                ),
                                child: Icon(
                                  Icons.remove_rounded,
                                  size: 20.0,
                                ),
                              ),
                            ),

                            /// Counter
                            Text(
                              cartItem.quantity.toString(),
                              style: const TextStyle(
                                fontSize: 16.0,
                                color: AppColors.grey,
                              ),
                            ),

                            /// Increment Button
                            InkWell(
                              onTap: () async {
                                await SupabaseService.addCartItem(cartItem);
                              },
                              borderRadius: BorderRadius.circular(6.0),
                              child: Ink(
                                width: 25.0,
                                height: 25.0,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6.0),
                                ),
                                child: Icon(
                                  Icons.add_rounded,
                                  size: 20.0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  if (!isLastItem) const SizedBox(height: 16.0),
                ],
              );
            },
          );
        },
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          /// Price Summary
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                /// 'Total' Text
                Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                /// Total Price
                StreamBuilder<List<CartModel>>(
                  stream: _cartController.stream,
                  builder: (context, snapshot) {
                    final total =
                        snapshot.data?.fold<double>(
                          0.0,
                          (sum, item) => sum + (item.menu.price * item.quantity!),
                        ) ??
                        0.0;
                    return Text(
                      TextFormatter.toRupiah(total),
                      style: const TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          /// Gap
          const SizedBox(
            height: 16.0,
          ),

          /// Checkout Button
          Padding(
            padding: const EdgeInsets.fromLTRB(
              16.0,
              0.0,
              16.0,
              16.0,
            ),
            child: StreamBuilder(
              stream: _cartController.stream,
              builder: (context, snapshot) {
                final cartItems = snapshot.data ?? [];
                return ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return CheckoutPage(
                            cartItems: cartItems,
                          );
                        },
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brown,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size(
                      double.infinity,
                      kMinInteractiveDimension,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: const Text(
                    'Checkout',
                    style: TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ),

          /// Bottom Padding
          const SizedBox(
            height: 16.0,
          ),
        ],
      ),
    );
  }
}
