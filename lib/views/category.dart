import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/colors.dart';
import 'package:flutter_application_1/controllers/carscontroller.dart';
import 'package:flutter_application_1/controllers/categorycontroller.dart';
import 'package:flutter_application_1/controllers/homecontroller.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:get/get.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CategoryController());
    return Obx(() {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Categories'),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: 'Refresh categories',
              onPressed: controller.isLoading.value
                  ? null
                  : controller.getCategories,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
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
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1160),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Explore the collection',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Find a ride that matches your style.',
                          style: TextStyle(color: Colors.black54),
                        ),
                        const SizedBox(height: 20),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth >= 1000;
                            final double aspectRatio = isWide
                                ? 1.75
                                : constraints.maxWidth >= 600
                                ? 1.35
                                : 1.05;

                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: controller.categories.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: isWide ? 3 : 2,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                    childAspectRatio: aspectRatio,
                                  ),
                              itemBuilder: (context, index) {
                                final category = controller.categories[index];
                                return _CategoryCard(
                                  category: category,
                                  onTap: () async {
                                    final categoryId = int.tryParse(
                                      '${category['id']}',
                                    );
                                    if (categoryId == null) {
                                      Get.snackbar(
                                        'Category unavailable',
                                        'This category has an invalid ID.',
                                      );
                                      return;
                                    }

                                    final carsController =
                                        Get.isRegistered<CarsController>()
                                        ? Get.find<CarsController>()
                                        : Get.put(CarsController());
                                    carsController.selectCategory(
                                      categoryId,
                                      '${category['name']}',
                                    );
                                    Get.find<HomeController>()
                                        .updateActiveIndex(2);
                                    await carsController.getCars();
                                  },
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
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
    final carCount = '${category['car_count'] ?? 0}';
    final coverImage = _coverImage(name);
    final borderRadius = BorderRadius.circular(22);

    return Material(
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(gradient: _fallbackGradient(name)),
            ),
            if (coverImage != null)
              Image.network(
                '${ApiService.baseUrl}/carimages/${Uri.encodeComponent(coverImage)}',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.expand(),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x16000000),
                    Color(0x08000000),
                    Color(0xD9000000),
                  ],
                  stops: [0, 0.38, 1],
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
                child: const SizedBox(
                  width: 38,
                  height: 38,
                  child: Icon(
                    Icons.arrow_outward_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      height: 1.12,
                      fontWeight: FontWeight.w700,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 12)],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      '$carCount ${carCount == '1' ? 'vehicle' : 'vehicles'}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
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

  String? _coverImage(String name) {
    return switch (name) {
      'Racing Bikes' => 'BMW bike.jpg',
      'Tuned Cars' => 'Honda Civic Tuned.jpg',
      'Luxury Cars' => 'Mercedes Benz GLS 600 Maybach 2024.jpg',
      'Racing car' => 'AMG G GT3.jpg',
      'Classic and vintage' => 'vintage 66.jpg',
      'Muscle Cars' => 'Ford mustang.jpg',
      'Trucks' => 'RAM Truck.jpg',
      _ => null,
    };
  }

  LinearGradient _fallbackGradient(String name) {
    final colors = switch (name) {
      'Racing Bikes' => const [Color(0xFF173047), Color(0xFF487B83)],
      'Tuned Cars' => const [Color(0xFF142B46), Color(0xFF3B687C)],
      'Luxury Cars' => const [Color(0xFF30211F), Color(0xFF806348)],
      'Racing car' => const [Color(0xFF4A1719), Color(0xFFA64731)],
      'Classic and vintage' => const [Color(0xFF3A3828), Color(0xFF8A7651)],
      'Muscle Cars' => const [Color(0xFF492414), Color(0xFFA45124)],
      'Trucks' => const [Color(0xFF1E3230), Color(0xFF557267)],
      _ => [primaryColor, const Color(0xFF82695D)],
    };
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: colors,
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
