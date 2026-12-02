import 'package:flutter_application_1/services/api_service.dart';
import 'package:get/get.dart';

class OrdersController extends GetxController {
  final orders = <Map<String, dynamic>>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    getOrders();
  }

  Future<void> getOrders() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      orders.assignAll(await ApiService.instance.getOrders());
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } finally {
      isLoading.value = false;
    }
  }
}
