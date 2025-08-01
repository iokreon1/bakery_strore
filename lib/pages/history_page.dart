import 'package:flutter/material.dart';
import 'package:roti_q/constants/app_colors.dart';
import 'package:roti_q/models/order_model.dart';
import 'package:roti_q/services/supabase_service.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late final List<OrderModel> orders;

  @override
  void initState() {
    super.initState();
    orders = [];
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    final orders = await SupabaseService.fetchOrders();
    setState(() {
      this.orders.clear();
      this.orders.addAll(orders);
    });
  }

  @override
  void dispose() {
    orders.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text(
          'Riwayat Transaksi',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),
        backgroundColor: AppColors.brown,
      ),
      body: ListView.builder(
        itemCount: orders.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final order = orders[index];
          return Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                width: 1,
              ),
            ),
            child: Text(
              order.orderCode.toString(),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        },
      ),
    );
  }
}
