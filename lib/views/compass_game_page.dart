import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../services/auth_service.dart';
import '../services/wisata_service.dart';

class CompassGamePage extends StatefulWidget {
  const CompassGamePage({super.key});

  @override
  State<CompassGamePage> createState() => _CompassGamePageState();
}

class _CompassGamePageState extends State<CompassGamePage> {
  StreamSubscription<MagnetometerEvent>? magnetometerSubscription;

  final AuthService authService = AuthService();
  final WisataService wisataService = WisataService();

  double heading = 0;
  int targetDirection = 90;
  bool gameStarted = false;
  bool answered = false;

  final List<int> targets = [0, 90, 180, 270];

  // Offset sesuai HP kamu yang tadi sudah cocok.
  static const double offset = 270;

  @override
  void dispose() {
    magnetometerSubscription?.cancel();
    super.dispose();
  }

  void startGame() {
    setState(() {
      heading = 0;
      answered = false;
      gameStarted = true;
      targetDirection = targets[Random().nextInt(targets.length)];
    });

    magnetometerSubscription?.cancel();

    magnetometerSubscription = magnetometerEventStream().listen((event) {
      final angle = atan2(event.y, event.x) * (180 / pi);
      final headingFix = (angle + 360 + offset) % 360;

      setState(() {
        heading = headingFix;
      });
    });
  }

  double getDifference() {
    double diff = (heading - targetDirection).abs();
    return diff > 180 ? 360 - diff : diff;
  }

  String getDirectionLabel(int degree) {
    if (degree == 0) return 'Utara';
    if (degree == 90) return 'Timur';
    if (degree == 180) return 'Selatan';
    if (degree == 270) return 'Barat';
    return '-';
  }

  String getHeadingDirectionLabel(double degree) {
    if (degree >= 315 || degree < 45) return 'Utara';
    if (degree >= 45 && degree < 135) return 'Timur';
    if (degree >= 135 && degree < 225) return 'Selatan';
    return 'Barat';
  }

  Future<void> checkAnswer() async {
    if (!gameStarted || answered) return;

    final difference = getDifference();
    final isCorrect = difference <= 15;

    setState(() {
      answered = true;
      gameStarted = false;
    });

    magnetometerSubscription?.cancel();

    if (isCorrect) {
      final userId = await authService.getUserId();

      if (userId != null) {
        await wisataService.addPointToUser(userId, 20);
      }
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isCorrect ? 'Jawaban Benar!' : 'Jawaban Salah'),
        content: Text(
          isCorrect
              ? 'Arah kamu sudah tepat menuju ${getDirectionLabel(targetDirection)}.\n\n'
                  'Kamu mendapatkan +20 poin.'
              : 'Arah kamu sekarang menghadap ${getHeadingDirectionLabel(heading)} '
                  '(${heading.toStringAsFixed(1)}°).\n\n'
                  'Target yang benar adalah ${getDirectionLabel(targetDirection)} '
                  '($targetDirection°).\n\n'
                  'Selisih arah: ${difference.toStringAsFixed(1)}°.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              startGame();
            },
            child: const Text('Soal Baru'),
          ),
        ],
      ),
    );
  }

  void stopGame() {
    magnetometerSubscription?.cancel();

    setState(() {
      gameStarted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final targetLabel = getDirectionLabel(targetDirection);
    final difference = getDifference();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Tebak Arah Kompas'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Mini Game Tebak Arah',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          const Text(
            'Baca soal arah, lalu putar HP ke arah yang menurut kamu benar. '
            'Setelah yakin, tekan tombol OK untuk mengecek jawaban.',
          ),

          const SizedBox(height: 12),

          const Text(
            'Tips: gerakkan HP seperti angka 8 sebelum bermain agar sensor kompas lebih akurat.',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 24),

          Card(
            color: Colors.green.shade50,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Text(
                    'Soal:',
                    style: TextStyle(fontSize: 18),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Arahkan HP ke $targetLabel',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Target: $targetDirection°',
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.green.shade50,
                      border: Border.all(color: Colors.green, width: 3),
                    ),
                    child: Center(
                      child: Transform.rotate(
                        angle: -45 * pi / 180,
                        child: const Icon(
                          Icons.navigation,
                          size: 120,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    gameStarted
                        ? 'Putar HP ke arah jawabanmu, lalu tekan OK.'
                        : 'Tekan Mulai untuk mendapatkan soal.',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  const SizedBox(height: 24),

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
                          onPressed: gameStarted ? checkAnswer : null,
                          icon: const Icon(Icons.check),
                          label: const Text('OK'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: gameStarted ? stopGame : null,
                      icon: const Icon(Icons.stop),
                      label: const Text('Berhenti'),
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
                'Game ini menggunakan magnetometer untuk membaca arah medan magnet bumi seperti kompas.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}