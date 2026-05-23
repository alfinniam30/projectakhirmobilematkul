import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import 'database_service.dart';

class AuthService {
  final _storage = const FlutterSecureStorage();

  String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<void> loginWithFingerprintSession() async {
    await _storage.write(key: 'is_logged_in', value: 'true');
    await _storage.write(key: 'user_id', value: '1');
    await _storage.write(key: 'username', value: 'Pengguna Fingerprint');
  }
  
  Future<bool> register(String username, String password) async {
    final db = await DatabaseService.instance.database;

    final passwordHash = hashPassword(password);

    try {
      await db.insert(
        'users',
        UserModel(username: username, passwordHash: passwordHash).toMap(),
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> login(String username, String password) async {
    final db = await DatabaseService.instance.database;

    final passwordHash = hashPassword(password);

    final result = await db.query(
      'users',
      where: 'username = ? AND password_hash = ?',
      whereArgs: [username, passwordHash],
    );

    if (result.isNotEmpty) {
      final user = UserModel.fromMap(result.first);

      await _storage.write(key: 'is_logged_in', value: 'true');
      await _storage.write(key: 'user_id', value: user.id.toString());
      await _storage.write(key: 'username', value: user.username);

      return true;
    }

    return false;
  }

  Future<bool> isLoggedIn() async {
    final value = await _storage.read(key: 'is_logged_in');
    return value == 'true';
  }

  Future<String?> getUsername() async {
    return await _storage.read(key: 'username');
  }

  Future<void> logout() async {
    await _storage.deleteAll();
  }
  
  Future<int?> getUserId() async {
  final value = await _storage.read(key: 'user_id');
  if (value == null) return null;
  return int.tryParse(value);
}
}