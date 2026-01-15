import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cashier_app/controller/auth_controller.dart';
import 'package:cashier_app/screen/home_screen.dart';
import 'package:cashier_app/screen/setting.dart';
import 'package:cashier_app/utils/constans/colors.dart';
import 'package:cashier_app/utils/constans/size.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController _authController = AuthController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  // Untuk menandai error di field
  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    bool isLoggedIn = await _authController.checkLoginStatus();
    if (isLoggedIn) {
      String? role = await _authController.getRole();
      _navigateBasedOnRole(role);
    }
  }

  Future<void> _login() async {
    // Reset error
    setState(() {
      _emailError = null;
      _passwordError = null;
    });

    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      if (_emailController.text.isEmpty) _emailError = 'Email harus diisi';
      if (_passwordController.text.isEmpty) _passwordError = 'Password harus diisi';
      setState(() {});
      return;
    }

    if (!_isValidEmail(_emailController.text)) {
      _emailError = 'Format email tidak valid';
      setState(() {});
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await _authController.login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      setState(() => _isLoading = false);

      if (result['success'] == true) {
        String role = result['role'] ?? 'petugas';
        _showSnackbar('Berhasil', 'Login berhasil. Role: $role', AppColors.Blue);
        _navigateBasedOnRole(role);
      } else {
        // Tangani error email/password
        String msg = result['message'];
        if (msg == 'email_salah') {
          setState(() => _emailError = 'Email tidak terdaftar');
        } else if (msg == 'password_salah') {
          setState(() => _passwordError = 'Password salah');
        } else if (msg == 'email_dan_password_salah') {
          setState(() {
            _emailError = 'Email tidak terdaftar';
            _passwordError = 'Password salah';
          });
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackbar('Error', 'Terjadi kesalahan: $e', Colors.red);
    }
  }

  void _navigateBasedOnRole(String? role) {
    if (role?.toLowerCase() == 'admin') {
      Get.offAll(() => const HomeScreen());
    } else {
      Get.offAll(() => const SettingsScreen());
    }
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    return emailRegex.hasMatch(email);
  }

  void _showSnackbar(String title, String message, Color bgColor) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: bgColor,
      colorText: Colors.white,
      margin: const EdgeInsets.all(10),
      borderRadius: 8,
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: Sizes.xxl),
              Text(
                'CasHieR',
                style: TextStyle(
                  color: AppColors.Blue,
                  fontSize: Sizes.fontSizeB,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: Sizes.xxl),
              _buildTextField('Email', _emailController, false, _emailError),
              const SizedBox(height: Sizes.lg),
              _buildTextField('Password', _passwordController, true, _passwordError),
              const SizedBox(height: Sizes.lg),
              _isLoading
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      width: 370,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.Blue,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text(
                          'Masuk',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
      String label, TextEditingController controller, bool isPassword, String? errorText) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword ? _obscurePassword : false,
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText, // tampilkan error di bawah field
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Sizes.inputFieldRadius),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Sizes.inputFieldRadius),
            borderSide: BorderSide(
              color: errorText != null ? Colors.red : AppColors.Blue,
              width: 2,
            ),
          ),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                )
              : null,
        ),
      ),
    );
  }
}
