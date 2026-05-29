import 'package:flutter/material.dart';
import '../../models/order.dart' as order_model;
import '../../services/firebase_order_service.dart';
import '../../core/theme_utils.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  final OrderService _orderService = OrderService();
  order_model.OrderStatus? _filterStatus;

  // Group orders by shop owner
  Map<String, List<order_model.Order>> _groupOrdersByShop(List<order_model.Order> orders) {
    final grouped = <String, List<order_model.Order>>{};
    for (final order in orders) {
      final shopKey = order.shopName ?? order.shopOwnerId;
      if (!grouped.containsKey(shopKey)) {
        grouped[shopKey] = [];
      }
      grouped[shopKey]!.add(order);
    }
    // Sort by shop name
    final sortedKeys = grouped.keys.toList()..sort();
    final sortedMap = <String, List<order_model.Order>>{};
    for (final key in sortedKeys) {
      sortedMap[key] = grouped[key]!;
    }
    return sortedMap;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgSoft,
      body: SafeArea(
        child: StreamBuilder<List<order_model.Order>>(
          stream: _orderService.getAllOrders(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const AppLoadingSpinner();
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error: ${snapshot.error}',
                  style: const TextStyle(color: AppTheme.errorRed),
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const AppEmptyState(
                title: 'No Orders',
                subtitle: 'Orders will appear here when shop owners place them',
                icon: Icons.receipt_long_outlined,
              );
            }

            var orders = snapshot.data!;
            if (_filterStatus != null) {
              orders = orders.where((o) => o.status == _filterStatus).toList();
            }

            final groupedOrders = _groupOrdersByShop(orders);

            return Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: AppTheme.paddingM,
                    vertical: AppTheme.paddingS,
                  ),
                  padding: const EdgeInsets.all(AppTheme.paddingM),
                  decoration: BoxDecoration(
                    color: AppTheme.bgSurface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppTheme.bgBorder.withOpacity(0.5),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryTeal.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.receipt_long_rounded,
                          color: AppTheme.primaryTeal,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Orders',
                              style: TextStyle(
                                color: AppTheme.deepNavy,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Track fulfillment, status updates, and incoming requests.',
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.bgElevated,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppTheme.bgBorder.withOpacity(0.6),
                          ),
                        ),
                        child: Text(
                          '${orders.length} requests',
                          style: TextStyle(
                            color: AppTheme.deepNavy,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.paddingM),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          label: const Text('All'),
                          selected: _filterStatus == null,
                          labelStyle: TextStyle(
                            color: _filterStatus == null ? Colors.white : AppTheme.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                          backgroundColor: _filterStatus == null ? AppTheme.warmBlue : AppTheme.bgSurface,
                          selectedColor: AppTheme.warmBlue,
                          side: BorderSide(
                            color: _filterStatus == null ? AppTheme.warmBlue : AppTheme.bgBorder,
                          ),
                          onSelected: (selected) => setState(() => _filterStatus = null),
                        ),
                        const SizedBox(width: 8),
                        ...order_model.OrderStatus.values.map((status) {
                          final isSelected = _filterStatus == status;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(status.name),
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : AppTheme.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                              backgroundColor: isSelected ? AppTheme.softPeach : AppTheme.bgSurface,
                              selectedColor: AppTheme.softPeach,
                              side: BorderSide(
                                color: isSelected ? AppTheme.softPeach : AppTheme.bgBorder,
                              ),
                              onSelected: (selected) => setState(() => _filterStatus = status),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: AppTheme.paddingM),
                    itemCount: groupedOrders.length,
                    itemBuilder: (context, shopIndex) {
                      final shopName = groupedOrders.keys.elementAt(shopIndex);
                      final shopOrders = groupedOrders[shopName]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (shopOrders.isNotEmpty)
                            _buildShopHeader(shopOrders.first),
                          const SizedBox(height: AppTheme.paddingM),
                          ...shopOrders.map((order) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: OrderCard(
                                order: order,
                                onStatusChanged: (newStatus) {
                                  _orderService.updateOrderStatus(order.id, newStatus);
                                },
                              ),
                            );
                          }),
                          const SizedBox(height: 16),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildShopHeader(order_model.Order order) {
    return AppCard(
      borderColor: AppTheme.accentCyan,
      backgroundColor: Colors.white.withOpacity(0.03),
      padding: const EdgeInsets.all(AppTheme.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            order.shopName ?? 'Shop',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppTheme.accentCyan,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          _buildShopInfoRow('Owner:', order.shopOwnerName ?? 'N/A'),
          _buildShopInfoRow('Phone:', order.shopPhone ?? 'N/A'),
          _buildShopInfoRow('Address:', order.shopAddress ?? 'N/A'),
        ],
      ),
    );
  }

  Widget _buildShopInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textLight,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  final order_model.Order order;
  final Function(order_model.OrderStatus) onStatusChanged;

  const OrderCard({
    super.key,
    required this.order,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: AppTheme.bgSurface,
      borderColor: AppTheme.bgBorder,
      padding: const EdgeInsets.all(AppTheme.paddingM),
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
                    Text(
                      'Order #${order.id.substring(0, 8)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppTheme.deepNavy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.productName,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              DropdownButton<order_model.OrderStatus>(
                value: order.status,
                isDense: true,
                items: order_model.OrderStatus.values
                    .map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(
                            s.name,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ))
                    .toList(),
                onChanged: (status) {
                  if (status != null) {
                    onStatusChanged(status);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Qty: ${order.quantity} × ₹${order.unitPrice.toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Total: ₹${order.totalPrice.toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: AppTheme.deepNavy,
                ),
              ),
            ],
          ),
          if (order.notes != null && order.notes!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Notes: ${order.notes}',
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: AppTheme.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
