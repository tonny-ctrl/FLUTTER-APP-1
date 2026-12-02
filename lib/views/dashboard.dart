import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/dashboardcontroller.dart';
import 'package:flutter_application_1/controllers/logincontroller.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/utils/formatters.dart';
import 'package:get/get.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DashboardController());
    final username = Get.find<LoginController>().username.value;
    return Obx(() {
      return Scaffold(
        appBar: AppBar(title: const Text('Dashboard'), centerTitle: true),
        body: controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : controller.errorMessage.value.isNotEmpty
            ? _LoadError(
                message: controller.errorMessage.value,
                onRetry: controller.getDashboard,
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back, $username',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Here's how your showroom is doing today.",
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.4,
                      children: [
                        _StatCard(
                          stat: _Stat(
                            label: 'Cars Listed',
                            value: '${controller.stats['cars_listed'] ?? 0}',
                            icon: Icons.directions_car,
                          ),
                        ),
                        _StatCard(
                          stat: _Stat(
                            label: 'Sold',
                            value: '${controller.stats['sold_count'] ?? 0}',
                            icon: Icons.check_circle,
                          ),
                        ),
                        _StatCard(
                          stat: _Stat(
                            label: 'Pending',
                            value: '${controller.stats['pending_count'] ?? 0}',
                            icon: Icons.hourglass_bottom,
                          ),
                        ),
                        _StatCard(
                          stat: _Stat(
                            label: 'Revenue',
                            value: formatKes(controller.stats['revenue']),
                            icon: Icons.payments,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Featured Cars',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (controller.featuredCars.isEmpty)
                      const Text(
                        'No featured cars yet. Mark cars as featured in the database.',
                        style: TextStyle(color: Colors.grey),
                      )
                    else
                      SizedBox(
                        height: 190,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: controller.featuredCars.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (context, index) => _FeaturedCard(
                            car: controller.featuredCars[index],
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    const Text(
                      'Recent Activity',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (controller.activities.isEmpty)
                      const Text(
                        'No recent activity.',
                        style: TextStyle(color: Colors.grey),
                      )
                    else
                      ...controller.activities.map(
                        (activity) => _ActivityTile(activity: activity),
                      ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
      );
    });
  }
}

class _Stat {
  const _Stat({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});

  final _Stat stat;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: Colors.brown.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(stat.icon, color: Colors.brown),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stat.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    stat.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.car});

  final Map<String, dynamic> car;

  @override
  Widget build(BuildContext context) {
    final image = car['image'];
    return SizedBox(
      width: 220,
      child: Card(
        elevation: 2,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 90,
              width: double.infinity,
              child: image is String && image.isNotEmpty
                  ? Image.network(
                      '${ApiService.baseUrl}/carimages/${Uri.encodeComponent(image)}',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _carPlaceholder(),
                    )
                  : _carPlaceholder(),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${car['name'] ?? 'Car'} ${car['model_year'] ?? ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${car['mileage'] ?? 0} km',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatKes(car['price']),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.brown,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _carPlaceholder() {
    return Container(
      color: Colors.brown.withValues(alpha: 0.12),
      child: const Icon(Icons.directions_car, size: 54, color: Colors.brown),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity});

  final Map<String, dynamic> activity;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: Colors.brown.withValues(alpha: 0.12),
        child: Icon(
          _activityIcon(activity['activity_type']),
          color: Colors.brown,
        ),
      ),
      title: Text('${activity['title'] ?? ''}'),
      subtitle: Text(formatRelativeTime(activity['created_at'])),
    );
  }

  IconData _activityIcon(Object? type) {
    return switch (type) {
      'order' => Icons.shopping_cart,
      'inquiry' => Icons.chat,
      'favorite' => Icons.bookmark,
      'sale' => Icons.sell,
      _ => Icons.history,
    };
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
