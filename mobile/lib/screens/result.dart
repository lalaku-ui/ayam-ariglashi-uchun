import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;
  const ResultScreen({Key? key, required this.result}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final taomlar = (result['taomlar'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final jamiKaloriya = result['jami_kaloriya'] ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Tahlil natijasi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detekt qilingan taomlar',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            ...taomlar.map((taom) => Card(
              child: ListTile(
                leading: const Icon(Icons.restaurant, color: Colors.green),
                title: Text(taom['nom'] ?? 'Noma\'lum'),
                subtitle: Text(
                  '${taom['porsiya'] ?? ""} • ${taom['kaloriya'] ?? 0} kcal',
                ),
                trailing: Text(
                  '${((taom['ishonch'] ?? 0) * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            )).toList(),
            const SizedBox(height: 20),
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Jami kaloriya:'),
                    Text(
                      '$jamiKaloriya kcal',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: const Text('Saqlash'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
