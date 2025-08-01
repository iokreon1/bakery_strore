import 'package:flutter/material.dart';
import 'package:roti_q/constants/app_colors.dart';
import 'package:roti_q/models/cart_model.dart';
import 'package:roti_q/models/menu_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/supabase_service.dart';

class MenuDetailPage extends StatefulWidget {
  final MenuModel menu;

  const MenuDetailPage({
    super.key,
    required this.menu,
  });

  @override
  State<MenuDetailPage> createState() => _MenuDetailPageState();
}

class _MenuDetailPageState extends State<MenuDetailPage> {
  late final SupabaseClient _client;
  MenuModel? _menu;

  @override
  void initState() {
    super.initState();
    _client = Supabase.instance.client;
    _fetchMenuById(id: widget.menu.id);
  }

  Future<void> _fetchMenuById({
    required int id,
  }) async {
    try {
      final menu = await SupabaseService.fetchMenuById(id: id);

      setState(() {
        _menu = menu;
      });
    } catch (e) {
      debugPrint('Error loading menu by id: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Roti',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),
        backgroundColor: AppColors.brown,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            /// Image Header
            if (_menu != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  16.0,
                  16.0,
                  16.0,
                  0.0,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: Image.network(
                    _client.storage
                        .from('menus')
                        .getPublicUrl(
                          _menu!.imagePath,
                        ),
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 250.0,
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: const SizedBox(
                  height: 250.0,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),

            /// Gap
            const SizedBox(
              height: 8.0,
            ),

            /// Title and Description
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
              ),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    /// Name
                    Text(
                      _menu?.name ?? 'Loading...',
                      style: const TextStyle(
                        fontSize: 24.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    /// Gap
                    const SizedBox(
                      height: 4.0,
                    ),

                    /// Price
                    Text(
                      _menu?.price != null ? 'Rp ${_menu!.price.toStringAsFixed(0)}' : 'Loading...',
                      style: const TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w400,
                      ),
                    ),

                    /// Gap
                    const SizedBox(
                      height: 16.0,
                    ),

                    /// Description
                    Text(
                      'Deskripsi',
                      style: const TextStyle(
                        fontSize: 20.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    /// Gap
                    const SizedBox(
                      height: 4.0,
                    ),

                    /// Description Text
                    Text(
                      _menu?.description ?? 'Loading...',
                      style: const TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            /// Gap
            const SizedBox(
              height: 50.0,
            ),

            /// Add to Cart Button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: () async {
                  /// TODO: Implement add to cart functionality
                  /// Prepare the cart item
                  final cartItem = CartModel(
                    menu: _menu!,
                  );

                  /// Call the service to add the item to the cart
                  await SupabaseService.addCartItem(cartItem);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                      content: Text(
                        'Menu added to cart!',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 16.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      duration: Duration(
                        seconds: 2,
                      ),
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
                  'Add to Cart',
                  style: TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
