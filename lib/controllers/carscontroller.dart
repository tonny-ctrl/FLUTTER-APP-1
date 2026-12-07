import 'package:flutter_application_1/services/api_service.dart';
import 'package:get/get.dart';

import 'dashboardcontroller.dart';
import 'orderscontroller.dart';

class CarsController extends GetxController {
  final cars = <Map<String, dynamic>>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;
  final reservingCarId = RxnInt();
  final selectedCategoryId = RxnInt();
  final selectedCategoryName = ''.obs;

  List<Map<String, dynamic>> get visibleCars {
    final categoryId = selectedCategoryId.value;
    if (categoryId == null) return cars.toList();
    return cars
        .where((car) => int.tryParse('${car['category_id']}') == categoryId)
        .toList();
  }

  void selectCategory(int categoryId, String name) {
    selectedCategoryId.value = categoryId;
    selectedCategoryName.value = name;
  }

  void clearCategoryFilter() {
    selectedCategoryId.value = null;
    selectedCategoryName.value = '';
  }

  @override
  void onInit() {
    super.onInit();
    getCars();
  }

  Future<void> getCars() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      cars.assignAll(
        await ApiService.instance.getCars(
          categoryId: selectedCategoryId.value,
        ),
      );
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } finally {
      isLoading.value = false;
    }
  }

  Future<Map<String, dynamic>> reserveCar(int carId) async {
    reservingCarId.value = carId;
    try {
      final order = await ApiService.instance.reserveCar(carId);
      final carIndex = cars.indexWhere(
        (car) => int.tryParse('${car['id']}') == carId,
      );
      if (carIndex != -1) {
        cars[carIndex] = {...cars[carIndex], 'status': 'reserved'};
      }

      if (Get.isRegistered<OrdersController>()) {
        await Get.find<OrdersController>().getOrders();
      }
      if (Get.isRegistered<DashboardController>()) {
        await Get.find<DashboardController>().getDashboard();
      }
      return order;
    } finally {
      reservingCarId.value = null;
    }
  }
}
