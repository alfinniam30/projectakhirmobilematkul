import 'package:flutter/material.dart';
import '../services/llm_service.dart';

class AiPage extends StatefulWidget {
  const AiPage({super.key});

  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  final TextEditingController promptController =
      TextEditingController();

  String result = '';
  bool isLoading = false;

  Future<void> generateRecommendation() async {
    final prompt = promptController.text;

    if (prompt.isEmpty) {
      setState(() {
        result = 'Masukkan kebutuhan wisata terlebih dahulu.';
      });
      return;
    }

    setState(() {
      isLoading = true;
      result = '';
    });

    // =========================
    // ML SEDERHANA
    // =========================

    String kategori = 'wisata umum';

    if (prompt.toLowerCase().contains('alam')) {
      kategori = 'wisata alam';
    } else if (prompt.toLowerCase().contains('sejarah')) {
      kategori = 'wisata sejarah';
    } else if (prompt.toLowerCase().contains('pantai')) {
      kategori = 'wisata pantai';
    } else if (prompt.toLowerCase().contains('belanja')) {
      kategori = 'wisata belanja';
    }

    // =========================
    // LLM deepseek
    // =========================

    final aiResponse = await LlmService.askAI(
      '''
Anda adalah AI rekomendasi wisata Yogyakarta.

Kategori wisata:
$kategori

Kebutuhan pengguna:
$prompt

Berikan rekomendasi tempat wisata yang cocok,
singkat, jelas, dan menarik.
''',
    );

    setState(() {
      result = aiResponse;
      isLoading = false;
    });
  }

  @override
  void dispose() {
    promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('AI Wisata'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: promptController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Tulis kebutuhan wisata',
                hintText:
                    'Contoh: Saya ingin wisata alam murah',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: generateRecommendation,
              icon: const Icon(Icons.smart_toy),
              label: const Text('Cari Rekomendasi'),
            ),

            const SizedBox(height: 24),

            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SingleChildScrollView(
                        child: Text(
                          result,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}