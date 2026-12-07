import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/carscontroller.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/utils/formatters.dart';
import 'package:get/get.dart';

class CarsScreen extends StatefulWidget {
  const CarsScreen({super.key});

  @override
  State<CarsScreen> createState() => _CarsScreenState();
}

class _CarsScreenState extends State<CarsScreen> {
  late final CarsController carsController;

  @override
  void initState() {
    super.initState();
    carsController = Get.find<CarsController>();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final cars = carsController.visibleCars;
      final categoryName = carsController.selectedCategoryName.value;
      return Scaffold(
        appBar: AppBar(
          title: Text(categoryName.isEmpty ? 'Cars' : categoryName),
          actions: [
            if (categoryName.isNotEmpty)
              IconButton(
                onPressed: () async {
                  carsController.clearCategoryFilter();
                  await carsController.getCars();
                },
                tooltip: 'Show all cars',
                icon: const Icon(Icons.filter_alt_off),
              ),
            IconButton(
              onPressed: carsController.getCars,
              tooltip: 'Refresh cars',
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: carsController.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : carsController.errorMessage.value.isNotEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      carsController.errorMessage.value,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: carsController.getCars,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              )
            : cars.isEmpty
            ? Center(
                child: Text(
                  categoryName.isEmpty
                      ? 'No cars found'
                      : 'No $categoryName found',
                ),
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  final contentWidth = constraints.maxWidth < 1200
                      ? constraints.maxWidth
                      : 1200.0;
                  final crossAxisCount = contentWidth >= 1000
                      ? 3
                      : contentWidth >= 620
                      ? 2
                      : 1;

                  return Center(
                    child: SizedBox(
                      width: contentWidth,
                      child: GridView.builder(
                        padding: EdgeInsets.all(contentWidth < 620 ? 12 : 20),
                        itemCount: cars.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          mainAxisExtent: 360,
                        ),
                        itemBuilder: (context, index) {
                          final car = cars[index];
                          return _VehicleCard(
                            car: car,
                            onTap: () => _showCarDetails(car),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
      );
    });
  }

  void _showCarDetails(Map<String, dynamic> car) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _CarDetailsSheet(
        car: car,
        controller: carsController,
        onReserve: () => _reserveCar(car),
      ),
    );
  }

  Future<void> _reserveCar(Map<String, dynamic> car) async {
    final carId = int.tryParse('${car['id']}');
    if (carId == null) {
      Get.snackbar('Could not reserve car', 'This car has an invalid ID.');
      return;
    }

    try {
      final order = await carsController.reserveCar(carId);
      if (!mounted) return;
      Navigator.of(context).pop();
      Get.snackbar(
        'Reservation complete',
        'Order ${order['order_number']} has been created.',
      );
    } on ApiException catch (error) {
      await carsController.getCars();
      Get.snackbar('Could not reserve car', error.message);
    }
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.car, required this.onTap});

  final Map<String, dynamic> car;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final image = car['image'];
    final status = '${car['status'] ?? 'available'}';
    final normalizedStatus = status.toLowerCase();
    final statusColor = switch (normalizedStatus) {
      'available' => const Color(0xFF23734F),
      'reserved' => const Color(0xFF9A5A16),
      _ => const Color(0xFF5C5960),
    };

    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (image is String && image.isNotEmpty)
                    Image.network(
                      '${ApiService.baseUrl}/carimages/${Uri.encodeComponent(image)}',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const _CarImagePlaceholder(),
                    )
                  else
                    const _CarImagePlaceholder(),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status[0].toUpperCase() + status.substring(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox(
                        width: 36,
                        height: 36,
                        child: Icon(
                          Icons.arrow_outward_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${car['name'] ?? 'Car'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 15,
                        color: Colors.black54,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${car['model_year'] ?? 'Year not specified'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.black54),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          formatKes(car['price']),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: const Color(0xFF704B3E),
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    ],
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

class _CarImagePlaceholder extends StatelessWidget {
  const _CarImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.brown.withValues(alpha: 0.12),
      child: const Center(
        child: Icon(Icons.directions_car, size: 64, color: Colors.brown),
      ),
    );
  }
}

class _CarDetailsSheet extends StatelessWidget {
  const _CarDetailsSheet({
    required this.car,
    required this.controller,
    required this.onReserve,
  });

  final Map<String, dynamic> car;
  final CarsController controller;
  final VoidCallback onReserve;

  @override
  Widget build(BuildContext context) {
    final image = car['image'];
    final carId = int.tryParse('${car['id']}');
    final status = '${car['status'] ?? 'available'}'.toLowerCase();
    final isAvailable = status == 'available';
    final mileage = int.tryParse('${car['mileage'] ?? ''}') ?? 0;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: double.infinity,
                height: 210,
                child: image is String && image.isNotEmpty
                    ? Image.network(
                        '${ApiService.baseUrl}/carimages/${Uri.encodeComponent(image)}',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _carPlaceholder(),
                      )
                    : _carPlaceholder(),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${car['name'] ?? 'Car'} ${car['model_year'] ?? ''}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              formatKes(car['price']),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.brown,
              ),
            ),
            const SizedBox(height: 12),
            _DetailRow(
              label: 'Mileage',
              value: mileage > 0 ? '$mileage km' : 'Not specified',
            ),
            _DetailRow(
              label: 'Fuel',
              value: '${car['fuel_type'] ?? 'Not specified'}',
            ),
            _DetailRow(
              label: 'Transmission',
              value: '${car['transmission'] ?? 'Not specified'}',
            ),
            _DetailRow(
              label: 'Location',
              value: '${car['location'] ?? 'Not specified'}',
            ),
            _DetailRow(label: 'Status', value: _statusLabel(car['status'])),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: Obx(() {
                final isReserving = controller.reservingCarId.value == carId;
                return ElevatedButton.icon(
                  onPressed: isAvailable && !isReserving ? onReserve : null,
                  icon: isReserving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.bookmark_add),
                  label: Text(
                    isReserving
                        ? 'Reserving...'
                        : isAvailable
                        ? 'Reserve car'
                        : status == 'reserved'
                        ? 'Already reserved'
                        : 'Sold',
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(Object? value) {
    final status = '${value ?? 'available'}';
    return '${status[0].toUpperCase()}${status.substring(1)}';
  }

  Widget _carPlaceholder() {
    return Container(
      color: Colors.brown.withValues(alpha: 0.12),
      child: const Icon(Icons.directions_car, size: 64, color: Colors.brown),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
