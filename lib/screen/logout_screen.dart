import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cashier_app/screen/login_screen.dart'; // Import LoginScreen
import 'package:cashier_app/utils/constans/colors.dart'; // Assuming this is where AppColors are defined

class LogoutScreen extends StatelessWidget {
  const LogoutScreen({super.key});

  // Fungsi untuk logout
  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');  // Menghapus status login

    // Tampilkan snackbar logout berhasil
    Get.snackbar(
      "Logout Berhasil",
      "Anda telah berhasil logout",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.Blue,
      colorText: Colors.white,
    );

    // Kembali ke halaman login
    Get.offAll(() => const LoginScreen()); // Navigasi ke LoginScreen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => _logout(context), // Memanggil _logout
          child: const Text('Logout'),
        ),
      ),
    );
  }
}
