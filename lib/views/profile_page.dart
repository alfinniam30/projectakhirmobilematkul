import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/wisata_service.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService authService = AuthService();
  final WisataService wisataService = WisataService();
  final feedbackController = TextEditingController();

  String username = '-';
  int point = 0;
  int level = 1;
  String status = 'Penjelajah Pemula';

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final name = await authService.getUsername();
    final userId = await authService.getUserId();

    int userPoint = 0;

    if (userId != null) {
      userPoint = await wisataService.getUserPoint(userId);
    }

    setState(() {
      username = name ?? '-';
      point = userPoint;
      level = (point ~/ 50) + 1;
      status = getStatus(level);
    });
  }

  String getStatus(int level) {
    if (level >= 5) return 'Master Petualang';
    if (level >= 3) return 'Penjelajah Aktif';
    return 'Penjelajah Pemula';
  }

  Future<void> logout() async {
    await authService.logout();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  void saveFeedback() {
    if (feedbackController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saran dan kesan belum diisi')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saran dan kesan berhasil disimpan')),
    );

    feedbackController.clear();
  }

  @override
  void dispose() {
    feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progressValue = (point % 50) / 50;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Pengguna'),
      ),
      body: RefreshIndicator(
        onRefresh: loadProfile,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const CircleAvatar(
              radius: 55,
              child: Icon(Icons.person, size: 60),
            ),

            const SizedBox(height: 16),

            Center(
              child: Text(
                username,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            Center(
              child: Text(
                status,
                style: const TextStyle(fontSize: 16),
              ),
            ),

            const SizedBox(height: 24),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Icon(Icons.stars, size: 32),
                            const SizedBox(height: 6),
                            Text(
                              '$point',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text('Total Poin'),
                          ],
                        ),
                        Column(
                          children: [
                            const Icon(Icons.emoji_events, size: 32),
                            const SizedBox(height: 6),
                            Text(
                              '$level',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text('Level'),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Progress ke Level ${level + 1}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),

                    const SizedBox(height: 8),

                    LinearProgressIndicator(
                      value: progressValue,
                      minHeight: 10,
                    ),

                    const SizedBox(height: 8),

                    Text('${point % 50}/50 poin'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Card(
              child: ListTile(
                leading: const Icon(Icons.info),
                title: const Text('Informasi Gamifikasi'),
                subtitle: Text(
                  'Setiap menyelesaikan quest wisata, pengguna mendapat poin. '
                  'Setiap 50 poin, level pengguna akan naik.',
                ),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: feedbackController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Saran dan Kesan Mata Kuliah TPM',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: saveFeedback,
              icon: const Icon(Icons.save),
              label: const Text('Simpan Saran dan Kesan'),
            ),

            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: logout,
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}