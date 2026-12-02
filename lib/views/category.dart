import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/carscontroller.dart';
import 'package:flutter_application_1/controllers/categorycontroller.dart';
import 'package:flutter_application_1/controllers/homecontroller.dart';
import 'package:get/get.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CategoryController());
    return Obx(() {
      return Scaffold(
        appBar: AppBar(title: const Text('Categories'), centerTitle: true),
        body: controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : controller.errorMessage.value.isNotEmpty
            ? _LoadError(
                message: controller.errorMessage.value,
                onRetry: controller.getCategories,
              )
            : controller.categories.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No categories found. Add categories to the database '
                    'and assign cars to them.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.categories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.1,
                ),
                itemBuilder: (context, index) {
                  final category = controller.categories[index];
                  return _CategoryCard(
                    category: category,
                    onTap: () {
                      final categoryId = int.tryParse('${category['id']}');
                      if (categoryId == null) {
                        Get.snackbar(
                          'Category unavailable',
                          'This category has an invalid ID.',
                        );
                        return;
                      }

                      final carsController = Get.isRegistered<CarsController>()
                          ? Get.find<CarsController>()
                          : Get.put(CarsController());
                      carsController.selectCategory(
                        categoryId,
                        '${category['name']}',
                      );
                      Get.find<HomeController>().updateActiveIndex(2);
                    },
                  );
                },
              ),
      );
    });
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.onTap});

  final Map<String, dynamic> category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = '${category['name'] ?? 'Category'}';
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 60,
                width: 60,
                decoration: BoxDecoration(
                  color: Colors.brown.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _categoryIcon(category['icon']),
                  size: 32,
                  color: Colors.brown,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${category['car_count'] ?? 0} cars',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(Object? iconName) {
    return switch (iconName) {
      'directions_car_filled' => Icons.directions_car_filled,
      'electric_car' => Icons.electric_car,
      'local_shipping' => Icons.local_shipping,
      'airport_shuttle' => Icons.airport_shuttle,
      'two_wheeler' => Icons.two_wheeler,
      'star' => Icons.star,
      'time_to_leave' => Icons.time_to_leave,
      _ => Icons.directions_car,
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
