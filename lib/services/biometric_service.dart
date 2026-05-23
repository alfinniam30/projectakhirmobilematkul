import 'package:local_auth/local_auth.dart';

class BiometricService {
  final LocalAuthentication auth = LocalAuthentication();

  Future<bool> scanFingerprint() async {
    try {
      return await auth.authenticate(
        localizedReason: 'Gunakan sidik jari untuk masuk ke TripQuest',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } catch (e) {
      print('BIOMETRIC ERROR: $e');
      return false;
    }
  }
}