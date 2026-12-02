import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/colors.dart';
import 'package:flutter_application_1/controllers/logincontroller.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:get/get.dart';

TextEditingController usernameController = TextEditingController();
TextEditingController passwordController = TextEditingController();
LoginController loginController = Get.put(LoginController());

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    usernameController.text = loginController.readUsername();
    return Scaffold(
      appBar: AppBar(
        title: Text("Daystar Application"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [Image.asset("logo.jpeg", height: 100, width: 200)],
            ),
            SizedBox(height: 25),
            Text(
              "Enter username",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            TextField(
              controller: usernameController,
              decoration: InputDecoration(
                hintText: "Enter username or email",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
                suffixIcon: Icon(Icons.visibility),
              ),
            ),
            SizedBox(height: 25),
            Text(
              "Enter password",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                hintText: "Enter your password",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
                suffixIcon: Icon(Icons.visibility),
              ),
            ),
            SizedBox(height: 25),
            Obx(
              () => MaterialButton(
                onPressed: loginController.isLoading.value
                    ? null
                    : () async {
                        final identifier = usernameController.text.trim();
                        final password = passwordController.text;
                        if (identifier.isEmpty || password.isEmpty) {
                          Get.snackbar(
                            "Error!",
                            "Please enter both your username and password",
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: primaryColor,
                            colorText: Colors.white,
                          );
                          return;
                        }

                        loginController.isLoading.value = true;
                        try {
                          final session = await ApiService.instance.login(
                            identifier,
                            password,
                          );
                          final username = session.username;
                          loginController.saveSession(username, session.token);
                          passwordController.clear();
                          Get.offAndToNamed("/home");
                          Get.snackbar(
                            "Login Successful!",
                            "Welcome, $username",
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: primaryColor,
                            colorText: Colors.white,
                          );
                        } on ApiException catch (error) {
                          Get.snackbar(
                            "Login Failed",
                            error.message,
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: primaryColor,
                            colorText: Colors.white,
                          );
                        } finally {
                          loginController.isLoading.value = false;
                        }
                      },
                color: primaryColor,
                height: 50,
                minWidth: double.infinity,
                child: loginController.isLoading.value
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text("Login"),
              ),
            ),
            Row(
              children: [
                Text("No Account?"),
                SizedBox(width: 5),
                GestureDetector(
                  child: Text(
                    "Register",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  onTap: () {
                    Get.toNamed("/registration");
                  },
                ),
                Spacer(),
                Text("Forgot password?"),
                SizedBox(width: 5),
                Text(
                  "Recover",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
