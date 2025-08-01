import 'package:flutter/material.dart';
import 'package:roti_q/constants/app_colors.dart';
import 'package:roti_q/models/menu_model.dart';
import 'package:roti_q/pages/add_menu_page.dart';
import 'package:roti_q/pages/cart_page.dart';
import 'package:roti_q/utils/text_formatter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/supabase_service.dart';
import 'menu_detail_page.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  late final SupabaseClient _client;
  late List<MenuModel> _menus;

  @override
  void initState() {
    super.initState();
    _client = Supabase.instance.client;
    _menus = [];
    _fetchMenus();
  }

  Future<void> _fetchMenus() async {
    try {
      final menus = await SupabaseService.fetchMenus();

      setState(() {
        _menus = menus;
      });
    } catch (e) {
      debugPrint('Error loading menu items: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text(
          'Roti Barokah',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),
        backgroundColor: AppColors.brown,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.shopping_cart,
              color: AppColors.white,
            ),
            onPressed: () {
              /// TODO: Implement navigate to cart page
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return const CartPage();
                  },
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchMenus,
        child: GridView.builder(
          padding: EdgeInsets.only(
            left: 16.0,
            top: 16.0,
            right: 16.0,
          ),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 305 / 358,
            crossAxisSpacing: 18.0,
            mainAxisSpacing: 8,
          ),
          itemCount: _menus.length,
          itemBuilder: (context, index) {
            final menuItem = _menus[index];
            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return MenuDetailPage(
                        menu: menuItem,
                      );
                    },
                  ),
                );
              },
              borderRadius: BorderRadius.circular(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: Image.network(
                        _client.storage
                            .from('menus')
                            .getPublicUrl(
                              menuItem.imagePath,
                            ),
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8.0,
                      horizontal: 4.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          menuItem.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          TextFormatter.toRupiah(menuItem.price),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          /// TODO: Implement navigate to add menu page
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) {
                return const AddMenuPage();
              },
            ),
          );
        },
        backgroundColor: AppColors.brown,
        child: const Icon(
          Icons.add_rounded,
          color: AppColors.white,
        ),
      ),
    );
  }
}
