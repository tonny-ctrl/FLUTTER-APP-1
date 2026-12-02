import 'package:flutter_application_1/services/api_service.dart';
import 'package:get/get.dart';

class CategoryController extends GetxController {
  final categories = <Map<String, dynamic>>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    getCategories();
  }

  Future<void> getCategories() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      categories.assignAll(await ApiService.instance.getCategories());
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } finally {
      isLoading.value = false;
    }
  }
}
