import 'package:flutter_application_1/services/api_service.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  final profile = Rxn<Map<String, dynamic>>();
  final isLoading = true.obs;
  final errorMessage = ''.obs;
  final isSaving = false.obs;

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

  Future<Map<String, dynamic>> updateProfile({
    required String username,
    required String email,
    String? phone,
    String? address,
  }) async {
    isSaving.value = true;
    try {
      final updated = await ApiService.instance.updateProfile(
        username: username,
        email: email,
        phone: phone,
        address: address,
      );
      profile.value = updated;
      return updated;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    isSaving.value = true;
    try {
      await ApiService.instance.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } finally {
      isSaving.value = false;
    }
  }
}
