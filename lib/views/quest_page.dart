import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class QuestPage extends StatelessWidget {
  const QuestPage({super.key});

  final List<Map<String, String>> quests = const [
    {
      'title': 'Jelajah Alam',
      'desc': 'Cari 1 tempat wisata kategori alam',
      'point': '10 poin',
    },
    {
      'title': 'Ahli Sejarah',
      'desc': 'Buka detail wisata sejarah',
      'point': '15 poin',
    },
    {
      'title': 'Pemain Game',
      'desc': 'Mainkan mini game gyroscope',
      'point': '20 poin',
    },
  ];

  void showReminder() {
    NotificationService.instance.showQuestNotification();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quest Wisata'),
        actions: [
          IconButton(
            onPressed: showReminder,
            icon: const Icon(Icons.notifications),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.green.shade50,
            child: const ListTile(
              leading: Icon(Icons.info),
              title: Text('Sistem Quest'),
              subtitle: Text(
                'Selesaikan aktivitas wisata untuk mendapatkan poin dan menaikkan level.',
              ),
            ),
          ),

          const SizedBox(height: 12),

          ...quests.map(
            (quest) => Card(
              child: ListTile(
                leading: const Icon(Icons.flag),
                title: Text(quest['title']!),
                subtitle: Text(quest['desc']!),
                trailing: Text(quest['point']!),
              ),
            ),
          ),
        ],
      ),
    );
  }
}