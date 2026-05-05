import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../theme/app_settings.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import '../services/auth_service.dart';
import '../utils/firebase_error_helper.dart';
import 'main_layout.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Giriş bilgilerini yakalamak için controller'lar
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isObscure = true;

  // Giriş kontrol fonksiyonu
  Future<void> _handleLogin() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    // 1. Boş alan kontrolü
    if (email.isEmpty || password.isEmpty) {
      _showSnackbar("Lütfen e-posta ve şifrenizi girin!", Colors.orange);
      return;
    }

    try {
      // Firebase Giriş
      final user = await AuthService().login(email, password);

      if (user != null) {
        debugPrint('Giriş başarılı: ${user.email}');
        _showSnackbar("Hoş geldiniz!", Colors.green);

        if (mounted) {
          context.read<AppSettings>().setGuest(false);
          // Kesin çözüm için Navigator'ı temizleyerek ana sayfaya git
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

  Future<void> _handleGuestLogin() async {
    try {
      final user = await AuthService().loginAnonymously();
      if (user != null) {
        _showSnackbar("Misafir olarak devam ediliyor.", Colors.blue);
        if (mounted) {
          context.read<AppSettings>().setGuest(true);
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const MainLayout()),
            (route) => false,
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      debugPrint("Giriş Hatası: ${e.code}");
      String msg = getFirebaseErrorMessage(e.code);
      if (e.code == 'operation-not-allowed') {
        msg =
            "Misafir girişi Firebase konsolunda kapalı. Lütfen yöneticiyle iletişime geçin.";
      }
      _showSnackbar(msg, Colors.red);
    } catch (e) {
      debugPrint("Giriş Hatası: $e");
      _showSnackbar('Misafir girişi başarısız oldu.', Colors.red);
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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 100),
              const Text(
                'Tekrar Hos Geldin!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              const Text(
                'Nivovax dünyasına giriş yap ve okuma listene devam et.',
                style: TextStyle(fontSize: 15, color: Colors.grey, height: 1.5),
              ),
              const SizedBox(height: 40),

              // Email Alanı
              _buildTextField(
                'E-posta Adresi',
                Icons.email_outlined,
                _emailController,
              ),
              const SizedBox(height: 20),

              // Şifre Alanı
              _buildPasswordField(),

              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ForgotPasswordScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    'Sifremi Unuttum',
                    style: TextStyle(color: Color(0xFF6366F1)),
                  ),
                ),
              ),

              const SizedBox(height: 20),
              _buildLoginButton(),
              const SizedBox(height: 15),
              _buildGuestButton(),

              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Hesabın yok mu? "),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      "Hemen Kaydol",
                      style: TextStyle(
                        color: Color(0xFF6366F1),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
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

  Widget _buildPasswordField() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: TextField(
        controller: _passwordController,
        obscureText: _isObscure,
        decoration: InputDecoration(
          hintText: 'Sifre',
          prefixIcon: const Icon(
            Icons.lock_outline_rounded,
            color: Colors.grey,
            size: 22,
          ),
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

  Widget _buildLoginButton() {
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
        onPressed: _handleLogin,
        child: const Text(
          'Giris Yap',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildGuestButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFE5E7EB)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        onPressed: _handleGuestLogin,
        child: const Text(
          'Giriş Yapmadan Devam Et',
          style: TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
