import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/colors.dart';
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
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 1000;
                        final columns = isWide ? 4 : 2;
                        final double aspectRatio = isWide
                            ? 2
                            : constraints.maxWidth >= 600
                            ? 1.75
                            : 1;

                        return GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: columns,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: aspectRatio,
                          children: [
                            _StatCard(
                              stat: _Stat(
                                label: 'Cars Listed',
                                value:
                                    '${controller.stats['cars_listed'] ?? 0}',
                                description: 'Total inventory',
                                icon: Icons.directions_car,
                                color: primaryColor,
                              ),
                            ),
                            _StatCard(
                              stat: _Stat(
                                label: 'Sold',
                                value: '${controller.stats['sold_count'] ?? 0}',
                                description: 'Cars marked sold',
                                icon: Icons.check_circle,
                                color: const Color(0xFF657D62),
                              ),
                            ),
                            _StatCard(
                              stat: _Stat(
                                label: 'Processing',
                                value:
                                    '${controller.stats['pending_count'] ?? 0}',
                                description: 'Orders in progress',
                                icon: Icons.hourglass_bottom,
                                color: const Color(0xFFAA7845),
                              ),
                            ),
                            _StatCard(
                              stat: _Stat(
                                label: 'Revenue',
                                value: formatKes(controller.stats['revenue']),
                                description: 'From delivered orders',
                                icon: Icons.payments,
                                color: const Color(0xFF64778A),
                              ),
                            ),
                          ],
                        );
                      },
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
  const _Stat({
    required this.label,
    required this.value,
    required this.description,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String description;
  final IconData icon;
  final Color color;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});

  final _Stat stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: stat.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: stat.color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: stat.color.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  stat.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: stat.color,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: stat.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(stat.icon, color: stat.color, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              stat.value,
              style: const TextStyle(
                fontSize: 29,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.7,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            stat.description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.black.withValues(alpha: 0.58),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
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
