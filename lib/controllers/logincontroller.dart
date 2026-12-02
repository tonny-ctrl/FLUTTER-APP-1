import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class LoginController extends GetxController {
  var username = "".obs;
  final isLoading = false.obs;
  final store = GetStorage();

  void saveSession(String username, String token) {
    this.username.value = username;
    store.write('username', username);
    store.write('authToken', token);
  }

  void clearSession() {
    username.value = '';
    store.remove('username');
    store.remove('authToken');
  }

  String readUsername() => store.read('username') ?? "";
}
