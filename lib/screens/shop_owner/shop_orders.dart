import 'package:flutter/material.dart';
import 'dart:ui';
import '../../models/order.dart' as order_model;
import '../../services/firebase_order_service.dart';
import '../../services/firebase_auth_service.dart';
import '../../core/theme_utils.dart';

class ShopOrdersScreen extends StatefulWidget {
  const ShopOrdersScreen({super.key});

  @override
  State<ShopOrdersScreen> createState() => _ShopOrdersScreenState();
}

class _ShopOrdersScreenState extends State<ShopOrdersScreen> {
  final OrderService _orderService = OrderService();
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgSoft,
      body: SafeArea(
        child: StreamBuilder<String?>(
          stream: _authService.authStateChanges.map((user) => user?.uid),
          builder: (context, authSnapshot) {
            if (!authSnapshot.hasData || authSnapshot.data == null) {
              return const AppLoadingSpinner();
            }

            return StreamBuilder<List<order_model.Order>>(
              stream: _orderService.getShopOwnerOrders(authSnapshot.data!),
              builder: (context, orderSnapshot) {
                // Handle error state
                if (orderSnapshot.hasError) {
                  print('Order stream error: ${orderSnapshot.error}');
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: AppTheme.errorRed),
                        const SizedBox(height: 16),
                        Text('Error loading orders', style: TextStyle(color: AppTheme.deepNavy, fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Text('${orderSnapshot.error}', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                      ],
                    ),
                  );
                }

                // Show loading spinner only on initial wait
                if (orderSnapshot.connectionState == ConnectionState.waiting && !orderSnapshot.hasData) {
                  return const AppLoadingSpinner();
                }

                // Handle no data or empty orders
                final orders = orderSnapshot.data ?? [];
                if (orders.isEmpty) {
                  return const AppEmptyState(
                    title: 'No Orders Yet',
                    subtitle: 'Your orders will appear here',
                    icon: Icons.shopping_bag_outlined,
                    iconColor: AppTheme.accentCyan,
                  );
                }

                return CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      floating: true,
                      pinned: true,
                      elevation: 0,
                      backgroundColor: AppTheme.bgSoft,
                      expandedHeight: 140,
                      flexibleSpace: FlexibleSpaceBar(
                        background: Container(
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                          decoration: BoxDecoration(
                            color: AppTheme.bgSoft,
                            border: Border(
                              bottom: BorderSide(
                                color: AppTheme.bgBorder.withOpacity(0.35),
                                width: 1,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Row(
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
                                          'My Orders',
                                          style: TextStyle(
                                            fontSize: 30,
                                            fontWeight: FontWeight.w900,
                                            color: AppTheme.deepNavy,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Track the status of every order from the shop.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textSecondary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.bgSurface,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppTheme.bgBorder.withOpacity(0.55),
                                  ),
                                ),
                                child: Text(
                                  '${orderSnapshot.data!.length} active orders',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.deepNavy,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.paddingM,
                        vertical: AppTheme.paddingS,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final order = orderSnapshot.data![index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: FuturisticOrderCard(order: order),
                            );
                          },
                          childCount: orderSnapshot.data!.length,
                        ),
                      ),
                    ),
                    SliverPadding(padding: const EdgeInsets.only(bottom: AppTheme.navBarHeight + 20)),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class FuturisticOrderCard extends StatefulWidget {
  final order_model.Order order;

  const FuturisticOrderCard({super.key, required this.order});

  @override
  State<FuturisticOrderCard> createState() => _FuturisticOrderCardState();
}

class _FuturisticOrderCardState extends State<FuturisticOrderCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getStatusColor(order_model.OrderStatus status) {
    switch (status) {
      case order_model.OrderStatus.pending:
        return Colors.amber.shade400;
      case order_model.OrderStatus.confirmed:
        return Colors.cyan.shade400;
      case order_model.OrderStatus.delivered:
        return Colors.green.shade400;
      case order_model.OrderStatus.cancelled:
        return Colors.red.shade400;
    }
   // return Colors.grey.shade400;
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(widget.order.status);

    return ScaleTransition(
      scale: _scaleAnimation,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: double.infinity,
          transform: Matrix4.identity()
            ..translate(0.0, _isHovered ? -8.0 : 0.0),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: statusColor.withOpacity(_isHovered ? 0.4 : 0.15),
                  blurRadius: _isHovered ? 30 : 15,
                  spreadRadius: _isHovered ? 2 : 0,
                  offset: Offset(0, _isHovered ? 10 : 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.08),
                        Colors.white.withOpacity(0.02),
                      ],
                    ),
                    border: Border.all(
                      color: statusColor.withOpacity(0.3),
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header with Order ID and Status
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 4,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: statusColor,
                                          borderRadius: BorderRadius.circular(2),
                                          boxShadow: [
                                            BoxShadow(
                                              color: statusColor.withOpacity(0.5),
                                              blurRadius: 8,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Order #${widget.order.id.substring(0, 8).toUpperCase()}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 15,
                                              color: Colors.white,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            widget.order.productName,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 12,
                                              color: Colors.cyan.shade200.withOpacity(0.8),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    statusColor.withOpacity(0.2),
                                    statusColor.withOpacity(0.05),
                                  ],
                                ),
                                border: Border.all(
                                  color: statusColor.withOpacity(0.5),
                                  width: 1.5,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: statusColor,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: statusColor.withOpacity(0.6),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    widget.order.status.name.toUpperCase(),
                                    style: TextStyle(
                                      color: statusColor,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Divider
                        Container(
                          height: 1,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                statusColor.withOpacity(0.3),
                                statusColor.withOpacity(0),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Order Details Grid
                        Row(
                          children: [
                            Expanded(
                              child: _buildDetailTile(
                                label: 'QUANTITY',
                                value: '${widget.order.quantity}',
                                suffix: 'units',
                                icon: Icons.inventory_2_outlined,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildDetailTile(
                                label: 'TOTAL',
                                value: '₹${widget.order.totalPrice.toStringAsFixed(0)}',
                                suffix: '',
                                icon: Icons.currency_rupee,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Timeline Info
                        Row(
                          children: [
                            Expanded(
                              child: _buildTimelineItem(
                                label: 'ORDERED',
                                date: _formatDate(widget.order.orderDate),
                                isActive: true,
                              ),
                            ),
                            if (widget.order.deliveryDate != null) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildTimelineItem(
                                  label: 'DELIVERED',
                                  date:
                                      _formatDate(widget.order.deliveryDate!),
                                  isActive: widget.order.status ==
                                      order_model.OrderStatus.delivered,
                                ),
                              ),
                            ],
                          ],
                        ),

                        // Notes Section
                        if (widget.order.notes != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.purple.shade900.withOpacity(0.2),
                                  Colors.blue.shade900.withOpacity(0.1),
                                ],
                              ),
                              border: Border.all(
                                color: Colors.purple.shade400.withOpacity(0.3),
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.sticky_note_2_outlined,
                                  color: Colors.purple.shade300,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    widget.order.notes!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.purple.shade200,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailTile({
    required String label,
    required String value,
    required String suffix,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.cyan.shade900.withOpacity(0.15),
            Colors.blue.shade900.withOpacity(0.08),
          ],
        ),
        border: Border.all(
          color: Colors.cyan.shade400.withOpacity(0.2),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.cyan.shade300, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.cyan.shade300.withOpacity(0.7),
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                if (suffix.isNotEmpty)
                  TextSpan(
                    text: ' $suffix',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Colors.cyan.shade200.withOpacity(0.6),
                    ),
                  ),
              ],
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required String label,
    required String date,
    required bool isActive,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isActive
              ? [
                  Colors.green.shade900.withOpacity(0.2),
                  Colors.green.shade900.withOpacity(0.05),
                ]
              : [
                  Colors.grey.shade900.withOpacity(0.1),
                  Colors.grey.shade900.withOpacity(0.05),
                ],
        ),
        border: Border.all(
          color: isActive
              ? Colors.green.shade400.withOpacity(0.3)
              : Colors.grey.shade700.withOpacity(0.3),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: isActive
                  ? Colors.green.shade300.withOpacity(0.8)
                  : Colors.grey.shade500.withOpacity(0.6),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            date,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isActive ? Colors.green.shade200 : Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

