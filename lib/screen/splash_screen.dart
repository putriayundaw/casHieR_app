
import 'package:cashier_app/screen/login_screen.dart';
import 'package:cashier_app/utils/constans/colors.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Menunggu selama 5 detik sebelum berpindah ke halaman login
    Future.delayed(const Duration(seconds: 1), () {
      // Pindah ke halaman LoginScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.Blue,  // Pastikan AppColors sudah didefinisikan
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,  // Agar teks di tengah
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'CasHieR',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),  // Menambahkan jarak antara dua teks
            Text(
              'App Mobile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
