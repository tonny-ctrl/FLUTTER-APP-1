import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/logincontroller.dart';
import 'package:flutter_application_1/controllers/profilecontroller.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:get/get.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileController());
    return Obx(() {
      if (controller.isLoading.value) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (controller.errorMessage.value.isNotEmpty) {
        return Scaffold(
          appBar: AppBar(title: const Text('Profile'), centerTitle: true),
          body: _LoadError(
            message: controller.errorMessage.value,
            onRetry: controller.getProfile,
          ),
        );
      }

      final profile = controller.profile.value;
      if (profile == null) {
        return const Scaffold(
          body: Center(child: Text('Profile information is unavailable.')),
        );
      }

      final username = '${profile['username'] ?? ''}';
      return Scaffold(
        appBar: AppBar(title: const Text('Profile'), centerTitle: true),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 10),
              CircleAvatar(
                radius: 55,
                backgroundColor: Colors.blueGrey,
                child: Text(
                  username.isEmpty ? '?' : username[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 44,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                username,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${profile['email'] ?? 'Email not provided'}',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _StatItem(
                    label: 'Orders',
                    value: '${profile['order_count'] ?? 0}',
                  ),
                  _StatItem(
                    label: 'Favorites',
                    value: '${profile['favorite_count'] ?? 0}',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.phone),
                title: const Text('Phone'),
                subtitle: Text(_providedValue(profile['phone'])),
              ),
              ListTile(
                leading: const Icon(Icons.location_on),
                title: const Text('Address'),
                subtitle: Text(_providedValue(profile['address'])),
              ),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Member since'),
                subtitle: Text(_memberSince(profile['created_at'])),
              ),
              const Divider(),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      await ApiService.instance.logout();
                      Get.find<LoginController>().clearSession();
                      Get.offAllNamed('/');
                    } on ApiException catch (error) {
                      Get.snackbar('Logout failed', error.message);
                    }
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Log Out'),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  static String _providedValue(Object? value) {
    if (value is! String || value.trim().isEmpty) return 'Not provided';
    return value;
  }

  static String _memberSince(Object? value) {
    final date = DateTime.tryParse('$value');
    if (date == null) return 'Not available';

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
