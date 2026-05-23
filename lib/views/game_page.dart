import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../services/notification_service.dart';
import '../services/auth_service.dart';
import '../services/wisata_service.dart';
import 'compass_game_page.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final AuthService authService = AuthService();
  final WisataService wisataService = WisataService();

  StreamSubscription<AccelerometerEvent>? gyroSubscription;

  double ballX = 0;
  double ballY = 0;
  int score = 0;
  bool gameStarted = false;

  @override
  void dispose() {
    gyroSubscription?.cancel();
    super.dispose();
  }

  void startGame() {
    setState(() {
      ballX = 0;
      ballY = 0;
      score = 0;
      gameStarted = true;
    });

    gyroSubscription?.cancel();

    gyroSubscription = accelerometerEventStream().listen((event) {
      if (!gameStarted) return;

      setState(() {
        ballX += event.x * 2;
        ballY += event.y * 2;

        if (ballX > 120) ballX = 120;
        if (ballX < -120) ballX = -120;
        if (ballY > 120) ballY = 120;
        if (ballY < -120) ballY = -120;

        if (ballX.abs() < 25 && ballY.abs() < 25) {
          score++;
        }
      });
    });
  }

  Future<void> stopGame() async {
    gyroSubscription?.cancel();

    setState(() {
      gameStarted = false;
    });

    final userId = await authService.getUserId();

    if (userId != null) {
      await wisataService.addPointToUser(userId, 20); // 🔥 FIX +20 poin
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Game Selesai'),
        content: const Text(
          'Kamu mendapatkan +20 poin dari mini game!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }


  void showGameNotification() {
    NotificationService.instance.showGameNotification();
  }

  @override
  Widget build(BuildContext context) {
    final ballLeft = 135 + ballX;
    final ballTop = 135 + ballY;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini Game Gyro Balance'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Mini Game Keseimbangan',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          const Text(
            'Miringkan HP untuk menjaga bola tetap berada di area tengah. '
            'Semakin lama bola berada di tengah, skor akan bertambah.',
          ),

          const SizedBox(height: 20),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Skor: $score',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Center(
                    child: Container(
                      width: 300,
                      height: 300,
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        border: Border.all(color: Colors.green, width: 2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.green,
                                  width: 3,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Text(
                                  'TARGET',
                                  style: TextStyle(fontSize: 9),
                                ),
                              ),
                            ),
                          ),

                          Positioned(
                            left: ballLeft,
                            top: ballTop,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: Colors.orange,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: startGame,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Mulai'),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: gameStarted ? stopGame : null,
                          icon: const Icon(Icons.stop),
                          label: const Text('Selesai'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: showGameNotification,
                      icon: const Icon(Icons.notifications_active),
                      label: const Text('Tampilkan Notifikasi Game'),
                    ),
                  ),
                  
                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CompassGamePage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.explore),
                      label: const Text('Game Kompas Arah Wisata'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Card(
            child: ListTile(
              leading: Icon(Icons.sensors),
              title: Text('Sensor yang digunakan'),
              subtitle: Text(
                'Mini game ini menggunakan sensor accelerometer untuk membaca kemiringan perangkat.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}