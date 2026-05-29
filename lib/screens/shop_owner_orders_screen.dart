import 'package:flutter/material.dart';
import '../core/theme_utils.dart';
import '../services/auth_service.dart';
import '../services/order_service.dart';
import '../models/order_model.dart' as order_model;

class ShopOwnerOrdersScreen extends StatelessWidget {
  const ShopOwnerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final OrderService orderService = OrderService();

    return FutureBuilder<String?>(
      future: authService.currentUser?.uid != null ? Future.value(authService.currentUser!.uid) : Future.value(null),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final userId = snapshot.data;
        if (userId == null) {
          return const Center(child: Text('User not found'));
        }

        return StreamBuilder<List<order_model.Order>>(
          stream: orderService.getShopOwnerOrders(userId),
          initialData: [],
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: AppTheme.errorRed),
                    const SizedBox(height: 16),
                    Text('Error loading orders', style: TextStyle(color: AppTheme.deepNavy, fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text('${snapshot.error}', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  ],
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting && snapshot.data!.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            final orders = snapshot.data ?? [];
            if (orders.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 64, color: AppTheme.textMuted),
                      const SizedBox(height: 16),
                      Text('No orders yet', style: TextStyle(color: AppTheme.deepNavy, fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text('Start browsing the marketplace to place your first order.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) => _buildOrderCard(context, orders[index]),
            );
          },
        );
      },
    );
  }

  Widget _buildOrderCard(BuildContext context, order_model.Order order) {
    if (order.status == null) {
      return Center(
        child: Text(
          'No orders yet',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
      );
    }

    final statusColor = _getStatusColor(order.status);
    return AppCard(
      backgroundColor: AppTheme.bgSurface,
      borderColor: AppTheme.bgBorder,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order #${order.id.substring(0, 8)}', style: TextStyle(color: AppTheme.deepNavy, fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(order.productName, style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(order.status.toString().split('.').last.toUpperCase(), style: TextStyle(color: statusColor, fontWeight: FontWeight.w700, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: _buildInfoColumn('Quantity', '${order.quantity} units')),
                Expanded(child: _buildInfoColumn('Unit Price', '₹${order.unitPrice.toStringAsFixed(2)}')),
                Expanded(child: _buildInfoColumn('Total', '₹${order.totalPrice.toStringAsFixed(2)}', valueColor: AppTheme.warmBlue)),
              ],
            ),
            const SizedBox(height: 14),
            Text('Ordered: ${_formatDate(order.orderDate)}', style: TextStyle(color: AppTheme.textPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
            if (order.deliveryDate != null) ...[
              const SizedBox(height: 8),
              Text('Delivered: ${_formatDate(order.deliveryDate!)}', style: TextStyle(color: AppTheme.sageGreen, fontSize: 12, fontWeight: FontWeight.w700)),
            ],
            if (order.notes != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.bgSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Notes: ${order.notes}', style: TextStyle(color: AppTheme.textPrimary, fontSize: 12, fontWeight: FontWeight.w500)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: AppTheme.textPrimary, fontSize: 12, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: valueColor ?? AppTheme.deepNavy, fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis),
      ],
    );
  }

  Color _getStatusColor(order_model.OrderStatus status) {
    switch (status) {
      case order_model.OrderStatus.pending:
        return AppTheme.softPeach;
      case order_model.OrderStatus.confirmed:
        return AppTheme.warmBlue;
      case order_model.OrderStatus.delivered:
        return AppTheme.sageGreen;
      case order_model.OrderStatus.cancelled:
        return AppTheme.errorRed;
        //default:
         // return AppTheme.softPeach;
    }
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
