// login_page.dart
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

const Color primaryBlue = Color(0xFF00CED1);
const Color secondaryBlue = Color(0xFF40E0D0);
const Gradient blueGradient = LinearGradient(
  colors: [Color(0xFF40E0D0), Color(0xFF00CED1)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;
  String errorMessage = '';
  bool showSuccess = false;

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutBack,
      ),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> handleLogin() async {
    if (emailController.text.trim().isEmpty || passwordController.text.isEmpty) {
      setState(() {
        errorMessage = 'Veuillez remplir tous les champs.';
        isLoading = false;
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
      showSuccess = false;
    });

    try {
      final result = await AuthService.login(
        emailController.text.trim(),
        passwordController.text.trim(),
      );

      setState(() => isLoading = false);

      if (result != null) {
        setState(() => showSuccess = true);
        await Future.delayed(const Duration(milliseconds: 1500));

        final role = result.role.toLowerCase();
        if (role == 'client') {
          Navigator.pushReplacementNamed(context, '/home-Client');
        } else if (role == 'propriétaire de maison') {
          Navigator.pushReplacementNamed(
            context,
            '/home_owner',
            arguments: result,
          );
        } else {
          setState(() {
            errorMessage = 'Rôle utilisateur inconnu.';
            showSuccess = false;
          });
        }
      } else {
        setState(() {
          errorMessage = 'Email ou mot de passe incorrect';
          showSuccess = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Erreur de connexion au serveur.';
      });
      debugPrint('Erreur lors de la connexion: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: blueGradient),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 30,
                    spreadRadius: 5,
                  )
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: Image.asset(
                      'assets/logobleu.png',
                      height: 100,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _inputDecoration('Email', Icons.email),
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: _inputDecoration('Mot de passe', Icons.lock),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/forgot_password'),
                      child: const Text('Mot de passe oublié', style: TextStyle(color: primaryBlue)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  if (errorMessage.isNotEmpty)
                    _buildMessageBox(errorMessage, isError: true),
                  if (showSuccess)
                    _buildMessageBox('Connexion réussie ! Redirection...', isError: false),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        elevation: 5,
                        shadowColor: Colors.black.withOpacity(0.2),
                      ),
                      child: isLoading
                          ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      )
                          : const Text('Se connecter', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, '/register-step1'),
                        child: const Text('Créer un compte', style: TextStyle(color: primaryBlue)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: primaryBlue, width: 1),
      ),
      contentPadding: const EdgeInsets.all(12),
      prefixIcon: Icon(icon, color: Colors.grey),
      hintText: label == 'Email' ? 'votre@email.com' : '••••••••',
    );
  }

  Widget _buildMessageBox(String message, {required bool isError}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isError ? const Color(0xFFf8d7da) : const Color(0xFFd4edda),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isError ? const Color(0xFFf5c6cb) : const Color(0xFFc3e6cb),
        ),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: isError ? const Color(0xFFdc3545) : const Color(0xFF155724),
        ),
      ),
    );
  }
}
