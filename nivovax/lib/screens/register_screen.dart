import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/DBHelper.dart';
import '../utils/firebase_error_helper.dart';
import 'main_layout.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Verileri kontrol etmek için Controller'larımızı tanımlıyoruz
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // Kayıt işlemini yapan fonksiyon
  Future<void> _handleRegister() async {
    String name = _nameController.text.trim();
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();
    String confirmPassword = _confirmPasswordController.text.trim();

    // Basit bir hata kontrolü
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showSnackbar("Lütfen tüm alanları doldurun!", Colors.red);
      return;
    }

    // Email format kontrolü
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      _showSnackbar("Geçersiz e-posta formatı.", Colors.red);
      return;
    }

    // Şifre uzunluk kontrolü
    if (password.length < 6) {
      _showSnackbar("Şifre en az 6 karakter olmalıdır.", Colors.red);
      return;
    }

    if (password != confirmPassword) {
      _showSnackbar("Şifreler uyuşmuyor!", Colors.red);
      return;
    }

    try {
      // Firebase Kayıt
      final user = await AuthService().register(email, password, name);

      if (user != null) {
        debugPrint('Kayıt başarılı: ${user.email}');

        // SQL veritabanına da kullanıcı adını kaydedelim (şifre hariç!)
        await DBHelper().saveUser({"username": name, "email": email});

        _showSnackbar("Hesabınız başarıyla oluşturuldu.", Colors.green);

        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const MainLayout()),
            (route) => false,
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      _showSnackbar(getFirebaseErrorMessage(e.code), Colors.red);
    } catch (e) {
      _showSnackbar('Beklenmedik bir hata oluştu.', Colors.red);
    }
  }

  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Yeni Hesap Olustur',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              const Text(
                'Binlerce kitap ve sosyal okuma deneyimi icin aramiza katil.',
                style: TextStyle(fontSize: 15, color: Colors.grey, height: 1.5),
              ),
              const SizedBox(height: 35),

              _buildTextField(
                'Ad Soyad',
                Icons.person_outline_rounded,
                _nameController,
              ),
              const SizedBox(height: 15),

              _buildTextField(
                'E-posta Adresi',
                Icons.email_outlined,
                _emailController,
              ),
              const SizedBox(height: 15),

              PasswordField(
                label: 'Sifre',
                icon: Icons.lock_outline_rounded,
                controller: _passwordController,
              ),
              const SizedBox(height: 15),

              PasswordField(
                label: 'Sifre Tekrar',
                icon: Icons.lock_reset_rounded,
                controller: _confirmPasswordController,
              ),

              const SizedBox(height: 30),
              _buildGradientButton(),
              const SizedBox(height: 30),

              const Center(
                child: Text(
                  'Kayit olarak Kullanım Koşulları\'nı kabul etmiş sayilirsiniz.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    IconData icon,
    TextEditingController controller,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: label,
          prefixIcon: Icon(icon, color: Colors.grey, size: 22),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  Widget _buildGradientButton() {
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
        onPressed: _handleRegister,
        child: const Text(
          'Hesabimi Olustur',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// 🔽 ŞİFRE ALANI (CONTROLLER DESTEKLİ) 🔽

class PasswordField extends StatefulWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;

  const PasswordField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _isObscure = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: TextField(
        controller: widget.controller,
        obscureText: _isObscure,
        decoration: InputDecoration(
          hintText: widget.label,
          prefixIcon: Icon(widget.icon, color: Colors.grey, size: 22),
          suffixIcon: IconButton(
            icon: Icon(
              _isObscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: Colors.grey,
            ),
            onPressed: () => setState(() => _isObscure = !_isObscure),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }
}
