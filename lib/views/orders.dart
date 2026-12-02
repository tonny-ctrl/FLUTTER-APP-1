import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/orderscontroller.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/utils/formatters.dart';
import 'package:get/get.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OrdersController());
    return Obx(() {
      return Scaffold(
        appBar: AppBar(title: const Text('My Orders'), centerTitle: true),
        body: controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : controller.errorMessage.value.isNotEmpty
            ? _LoadError(
                message: controller.errorMessage.value,
                onRetry: controller.getOrders,
              )
            : controller.orders.isEmpty
            ? const Center(child: Text('You have no orders yet.'))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: controller.orders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _OrderCard(order: controller.orders[index]);
                },
              ),
      );
    });
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Map<String, dynamic> order;

  @override
  Widget build(BuildContext context) {
    final status = '${order['status'] ?? ''}';
    final color = switch (status.toLowerCase()) {
      'delivered' => Colors.green,
      'shipped' => Colors.blue,
      'processing' => Colors.orange,
      'cancelled' => Colors.red,
      _ => Colors.grey,
    };
    final image = order['image'];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: image is String && image.isNotEmpty
                  ? Image.network(
                      '${ApiService.baseUrl}/carimages/${Uri.encodeComponent(image)}',
                      height: 56,
                      width: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _carPlaceholder(),
                    )
                  : _carPlaceholder(),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${order['car_name'] ?? 'Car'} ${order['model_year'] ?? ''}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '#${order['order_number'] ?? ''}  •  '
                    '${formatDate(order['order_date'])}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatKes(order['total_amount']),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status.isEmpty
                    ? 'Unknown'
                    : '${status[0].toUpperCase()}${status.substring(1)}',
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _carPlaceholder() {
    return Container(
      height: 56,
      width: 56,
      color: Colors.brown.withValues(alpha: 0.12),
      child: const Icon(Icons.directions_car, color: Colors.brown),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
