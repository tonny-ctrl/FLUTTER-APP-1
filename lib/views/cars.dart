import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/carscontroller.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/utils/formatters.dart';
import 'package:get/get.dart';

CarsController carsController = Get.put(CarsController());

class CarsScreen extends StatefulWidget {
  const CarsScreen({super.key});

  @override
  State<CarsScreen> createState() => _CarsScreenState();
}

class _CarsScreenState extends State<CarsScreen> {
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
                onPressed: carsController.clearCategoryFilter,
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
            : ListView.separated(
                itemCount: cars.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final car = cars[index];
                  final image = car['image'];
                  return ListTile(
                    onTap: () => _showCarDetails(car),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: image is String && image.isNotEmpty
                          ? Image.network(
                              '${ApiService.baseUrl}/carimages/${Uri.encodeComponent(image)}',
                              width: 90,
                              height: 64,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  _carPlaceholder(),
                            )
                          : _carPlaceholder(),
                    ),
                    title: Text('${car['name'] ?? 'Car'}'),
                    subtitle: Text(
                      '${car['model_year'] ?? ''} • '
                      '${_statusLabel(car['status'])}',
                    ),
                    trailing: Text(formatKes(car['price'])),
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

  String _statusLabel(Object? value) {
    final status = '${value ?? 'available'}';
    return '${status[0].toUpperCase()}${status.substring(1)}';
  }

  Widget _carPlaceholder() {
    return Container(
      width: 90,
      height: 64,
      color: Colors.brown.withValues(alpha: 0.12),
      child: const Icon(Icons.directions_car, color: Colors.brown),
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
            _DetailRow(label: 'Mileage', value: '${car['mileage'] ?? 0} km'),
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
