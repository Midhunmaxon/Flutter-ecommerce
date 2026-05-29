import 'package:flutter/material.dart';
import '../core/theme_utils.dart';
import '../services/order_service.dart';
import '../models/order_model.dart' as order_model;

class AdminOrdersManagementScreen extends StatefulWidget {
  const AdminOrdersManagementScreen({super.key});

  @override
  State<AdminOrdersManagementScreen> createState() => _AdminOrdersManagementScreenState();
}

class _AdminOrdersManagementScreenState extends State<AdminOrdersManagementScreen> {
  final OrderService _orderService = OrderService();
  String _selectedStatus = 'All';
  final List<String> _statusOptions = ['All', 'Pending', 'Confirmed', 'Delivered', 'Cancelled'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgSoft,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order Management',
                style: TextStyle(
                  color: AppTheme.deepNavy,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Monitor orders and update status from a calm dashboard.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 46,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _statusOptions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final status = _statusOptions[index];
                    final selected = _selectedStatus == status;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedStatus = status),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        decoration: BoxDecoration(
                          color: selected ? AppTheme.warmBlue : AppTheme.bgSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.bgBorder),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: selected ? Colors.white : AppTheme.deepNavy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              StreamBuilder<List<order_model.Order>>(
                stream: _orderService.getAllOrders(),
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

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final orders = snapshot.data ?? [];
                  if (orders.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Column(
                          children: [
                            Icon(Icons.receipt_long_outlined, size: 54, color: AppTheme.textMuted),
                            const SizedBox(height: 16),
                            Text('No orders yet', style: TextStyle(color: AppTheme.deepNavy, fontSize: 18, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 8),
                            Text('Orders will appear here once customers place them.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textSecondary)),
                          ],
                        ),
                      ),
                    );
                  }

                  var filteredOrders = orders;
                  if (_selectedStatus != 'All') {
                    final statusValue = order_model.OrderStatus.values.firstWhere(
                      (e) => e.toString().split('.').last.toLowerCase() == _selectedStatus.toLowerCase(),
                      orElse: () => order_model.OrderStatus.pending,
                    );
                    filteredOrders = orders.where((o) => o.status == statusValue).toList();
                  }

                  return ListView.separated(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: filteredOrders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      return _buildOrderCard(filteredOrders[index]);
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard(order_model.Order order) {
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order #${order.id.substring(0, 8)}', style: TextStyle(color: AppTheme.deepNavy, fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(order.productName, style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    order.status.toString().split('.').last.toUpperCase(),
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: _buildMetric('Quantity', '${order.quantity} units')),
                Expanded(child: _buildMetric('Unit Price', '₹${order.unitPrice.toStringAsFixed(2)}')),
                Expanded(child: _buildMetric('Total', '₹${order.totalPrice.toStringAsFixed(2)}', valueColor: AppTheme.warmBlue)),
              ],
            ),
            const SizedBox(height: 14),
            Text('Ordered: ${_formatDate(order.orderDate)}', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            if (order.deliveryDate != null) ...[
              const SizedBox(height: 8),
              Text('Delivered: ${_formatDate(order.deliveryDate!)}', style: TextStyle(color: AppTheme.sageGreen, fontSize: 12)),
            ],
            if (order.notes != null) ...[
              const SizedBox(height: 12),
              Text('Notes: ${order.notes}', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12), overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: valueColor ?? AppTheme.deepNavy, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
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
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
