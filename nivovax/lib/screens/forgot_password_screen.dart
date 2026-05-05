import 'package:flutter/material.dart';
import 'login_screen.dart';
import '../services/DBHelper.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  int _step = 1; // 1: Email/Telefon gir, 2: Kodu gir, 3: Yeni şifre gir

  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _sendCode() {
    String contact = _contactController.text.trim();
    if (contact.isEmpty) {
      _showSnackbar("Lütfen e-posta veya telefonunuzu girin", Colors.orange);
      return;
    }
    // Simülasyon: Kod gönderildi
    _showSnackbar("Kod gönderildi (Simülasyon Kodu: 123456)", Colors.green);
    setState(() => _step = 2);
  }

  void _verifyCode() {
    String code = _codeController.text.trim();
    if (code == "123456") {
      setState(() => _step = 3);
    } else {
      _showSnackbar("Hatalı kod!", Colors.red);
    }
  }

  Future<void> _resetPassword() async {
    String password = _passwordController.text.trim();
    if (password.length < 6) {
      _showSnackbar("Şifre en az 6 karakter olmalı", Colors.orange);
      return;
    }

    // DBHelper üzerinden şifre güncelleniyor
    bool success = await DBHelper().updateUserPassword(
      _contactController.text.trim(),
      password,
    );
    if (success) {
      _showSnackbar("Şifreniz başarıyla yenilendi!", Colors.green);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    } else {
      _showSnackbar(
        "Bu e-posta/telefon ile kayıtlı kullanıcı bulunamadı.",
        Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Şifremi Unuttum',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            Text(
              _step == 1
                  ? 'Kayıtlı e-posta adresinizi veya telefon numaranızı girerek şifre sıfırlama kodu isteyin.'
                  : _step == 2
                  ? 'Size gönderilen 6 haneli doğrulama kodunu girin.'
                  : 'Yeni şifrenizi belirleyin.',
              style: const TextStyle(
                fontSize: 15,
                color: Colors.grey,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),

            if (_step == 1) ...[
              _buildTextField(
                'E-posta veya Telefon',
                Icons.person_outline,
                _contactController,
              ),
              const SizedBox(height: 20),
              _buildButton('Kod Gönder', _sendCode),
            ],

            if (_step == 2) ...[
              _buildTextField(
                '6 Haneli Kod (123456)',
                Icons.lock_clock_outlined,
                _codeController,
              ),
              const SizedBox(height: 20),
              _buildButton('Kodu Doğrula', _verifyCode),
            ],

            if (_step == 3) ...[
              _buildTextField(
                'Yeni Şifre',
                Icons.lock_outline,
                _passwordController,
                isPassword: true,
              ),
              const SizedBox(height: 20),
              _buildButton('Şifreyi Yenile', _resetPassword),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    IconData icon,
    TextEditingController controller, {
    bool isPassword = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(
          hintText: label,
          prefixIcon: Icon(icon, color: Colors.grey, size: 22),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  Widget _buildButton(String text, VoidCallback onPressed) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
