import 'package:flutter/material.dart';

class ConversionPage extends StatefulWidget {
  const ConversionPage({super.key});

  @override
  State<ConversionPage> createState() => _ConversionPageState();
}

class _ConversionPageState extends State<ConversionPage> {
  final amountController = TextEditingController();

  String fromCurrency = 'IDR';
  String toCurrency = 'USD';
  String currencyResult = '-';

  String selectedTimeZone = 'WIB';
  String timeResult = '-';

  final Map<String, double> ratesToIdr = {
    'IDR': 1,
    'USD': 16000,
    'EUR': 17300,
    'JPY': 105,
  };

  final Map<String, int> timeOffsets = {
    'WIB': 7,
    'WITA': 8,
    'WIT': 9,
    'London': 0,
  };

  void convertCurrency() {
    final amount = double.tryParse(amountController.text);

    if (amount == null) {
      setState(() {
        currencyResult = 'Masukkan angka yang valid';
      });
      return;
    }

    final amountInIdr = amount * ratesToIdr[fromCurrency]!;
    final converted = amountInIdr / ratesToIdr[toCurrency]!;

    setState(() {
      currencyResult =
          '$amount $fromCurrency = ${converted.toStringAsFixed(2)} $toCurrency';
    });
  }

  void convertTime() {
    final nowUtc = DateTime.now().toUtc();
    final offset = timeOffsets[selectedTimeZone]!;
    final convertedTime = nowUtc.add(Duration(hours: offset));

    setState(() {
      timeResult =
          '${convertedTime.hour.toString().padLeft(2, '0')}:${convertedTime.minute.toString().padLeft(2, '0')} $selectedTimeZone';
    });
  }

  @override
  void initState() {
    super.initState();
    convertTime();
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currencies = ratesToIdr.keys.toList();
    final zones = timeOffsets.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Konversi Wisata'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Konversi Mata Uang',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Fitur ini membantu wisatawan memperkirakan biaya perjalanan dalam beberapa mata uang.',
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah uang',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.payments),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: fromCurrency,
                          decoration: const InputDecoration(
                            labelText: 'Dari',
                            border: OutlineInputBorder(),
                          ),
                          items: currencies
                              .map(
                                (currency) => DropdownMenuItem(
                                  value: currency,
                                  child: Text(currency),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              fromCurrency = value!;
                            });
                          },
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: toCurrency,
                          decoration: const InputDecoration(
                            labelText: 'Ke',
                            border: OutlineInputBorder(),
                          ),
                          items: currencies
                              .map(
                                (currency) => DropdownMenuItem(
                                  value: currency,
                                  child: Text(currency),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              toCurrency = value!;
                            });
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: convertCurrency,
                      icon: const Icon(Icons.currency_exchange),
                      label: const Text('Konversi Mata Uang'),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    currencyResult,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Konversi Waktu',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Fitur ini menampilkan waktu berdasarkan zona waktu tujuan wisata.',
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    value: selectedTimeZone,
                    decoration: const InputDecoration(
                      labelText: 'Pilih Zona Waktu',
                      border: OutlineInputBorder(),
                    ),
                    items: zones
                        .map(
                          (zone) => DropdownMenuItem(
                            value: zone,
                            child: Text(zone),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedTimeZone = value!;
                      });
                      convertTime();
                    },
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: convertTime,
                      icon: const Icon(Icons.access_time),
                      label: const Text('Lihat Waktu'),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    timeResult,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Zona waktu tersedia: WIB, WITA, WIT, dan London.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}