import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/biometric_service.dart';
import 'main_page.dart';
import 'register_page.dart';
import '../services/notification_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final AuthService authService = AuthService();
  final BiometricService biometricService = BiometricService();

Future<void> loginManual() async {
  final username = usernameController.text.trim();
  final password = passwordController.text.trim();

  if (username.isEmpty || password.isEmpty) {
    showMessage('Username dan password wajib diisi');
    return;
  }

  final success = await authService.login(username, password);

  if (!mounted) return;

  if (success) {

    // NOTIF LOGIN
    await NotificationService.instance
        .showLoginNotification('ayo mainkan game keseimbangan dan kumpulkan score');

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainPage()),
    );
  } else {
    showMessage('Username atau password salah');
  }
}

Future<void> loginFingerprint() async {
  final success = await biometricService.scanFingerprint();

  if (!mounted) return;

  if (success) {
    await authService.loginWithFingerprintSession();

    // NOTIF LOGIN FINGERPRINT
    await NotificationService.instance
        .showLoginNotification('ayo mainkan game keseimbangan dan kumpulkan score');

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainPage()),
    );
  } else {
    showMessage('Fingerprint gagal atau tidak tersedia');
  }
}

void goToRegister() {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const RegisterPage()),
  );
}

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ListView(
            shrinkWrap: true,
            children: [
              const Icon(Icons.travel_explore, size: 90),
              const SizedBox(height: 16),

              const Text(
                'TripQuest',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),

              const Text(
                'Pilih metode login',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              TextField(
                controller: usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: loginManual,
                icon: const Icon(Icons.login),
                label: const Text('Login dengan Username & Password'),
              ),

              const SizedBox(height: 10),

              OutlinedButton.icon(
                onPressed: loginFingerprint,
                icon: const Icon(Icons.fingerprint),
                label: const Text('Login Langsung dengan Fingerprint'),
              ),

              const SizedBox(height: 8),

              TextButton(
                onPressed: goToRegister,
                child: const Text('Belum punya akun? Daftar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}