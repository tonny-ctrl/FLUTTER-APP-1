import 'package:flutter_application_1/services/api_service.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  final profile = Rxn<Map<String, dynamic>>();
  final isLoading = true.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    getProfile();
  }

  Future<void> getProfile() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      profile.value = await ApiService.instance.getProfile();
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } finally {
      isLoading.value = false;
    }
  }
}
