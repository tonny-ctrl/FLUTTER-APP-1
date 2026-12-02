import 'package:flutter_application_1/services/api_service.dart';
import 'package:get/get.dart';

class DashboardController extends GetxController {
  final stats = <String, dynamic>{}.obs;
  final featuredCars = <Map<String, dynamic>>[].obs;
  final activities = <Map<String, dynamic>>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    getDashboard();
  }

  Future<void> getDashboard() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final response = await ApiService.instance.getDashboard();
      final responseStats = response['stats'];
      final responseCars = response['featured_cars'];
      final responseActivities = response['activities'];
      if (responseStats is! Map<String, dynamic> ||
          responseCars is! List ||
          responseActivities is! List) {
        throw const ApiException(
          'The server returned an invalid dashboard response.',
        );
      }

      stats.assignAll(responseStats);
      featuredCars.assignAll(_asRows(responseCars));
      activities.assignAll(_asRows(responseActivities));
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } finally {
      isLoading.value = false;
    }
  }

  List<Map<String, dynamic>> _asRows(List<dynamic> rows) {
    return rows.map((row) {
      if (row is! Map<String, dynamic>) {
        throw const ApiException(
          'The server returned an invalid dashboard record.',
        );
      }
      return row;
    }).toList();
  }
}
