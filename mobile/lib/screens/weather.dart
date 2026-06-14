import 'package:flutter/material.dart';
import '../services/api.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({Key? key}) : super(key: key);

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  Map<String, dynamic>? _havaData;
  Map<String, dynamic>? _prognozData;
  bool _loading = true;
  String? _xato;
  final TextEditingController _shaharCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _yuklash();
  }

  Future<void> _yuklash() async {
    setState(() {
      _loading = true;
      _xato = null;
    });
    try {
      // Default Tashkent koordinatalari (o'zingiz sozlang yoki GPS dan oling)
      final hava = await ApiService.havaOlish(41.2995, 69.2401);
      final prognoz = await ApiService.prognozOlish(41.2995, 69.2401);
      setState(() {
        _havaData = hava;
        _prognozData = prognoz;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _xato = 'Hava ma\'lumotlari olinmadi: $e';
        _loading = false;
      });
    }
  }

  String _iconlarni_ol(String holat) {
    switch (holat.toLowerCase()) {
      case 'clear':
        return '☀️';
      case 'clouds':
        return '☁️';
      case 'rain':
        return '🌧️';
      case 'thunderstorm':
        return '⛈️';
      case 'snow':
        return '❄️';
      case 'mist':
      case 'smoke':
      case 'haze':
        return '🌫️';
      default:
        return '🌤️';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _xato != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Xato: $_xato'),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _yuklash,
                        child: const Text('Qayta urinish'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _yuklash,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Joriy hava
                        if (_havaData != null) ...
                          [
                            Card(
                              elevation: 4,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.blue.shade400,
                                      Colors.blue.shade600,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  children: [
                                    Text(
                                      _havaData!['shahar'] ?? 'Noma\'lum',
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      '${_iconlarni_ol(_havaData!['holat'])} ${_havaData!['holat']}',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        color: Colors.white70,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                                      children: [
                                        Column(
                                          children: [
                                            Text(
                                              '${_havaData!['temperatura']?.toStringAsFixed(0) ?? "--"}°C',
                                              style: const TextStyle(
                                                fontSize: 40,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const Text(
                                              'Temperatura',
                                              style: TextStyle(
                                                color: Colors.white70,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          children: [
                                            Text(
                                              '${_havaData!['namlik'] ?? "--"}%',
                                              style: const TextStyle(
                                                fontSize: 32,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const Text(
                                              'Namlik',
                                              style: TextStyle(
                                                color: Colors.white70,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          children: [
                                            Text(
                                              '${_havaData!['shamol_tez']?.toStringAsFixed(1) ?? "--"} m/s',
                                              style: const TextStyle(
                                                fontSize: 32,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const Text(
                                              'Shamol',
                                              style: TextStyle(
                                                color: Colors.white70,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        Column(
                                          children: [
                                            Text(
                                              '${_havaData!['min_temp']?.toStringAsFixed(0) ?? "--"}°',
                                              style: const TextStyle(
                                                color: Colors.white70,
                                              ),
                                            ),
                                            const Text(
                                              'Min',
                                              style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          children: [
                                            Text(
                                              '${_havaData!['max_temp']?.toStringAsFixed(0) ?? "--"}°',
                                              style: const TextStyle(
                                                color: Colors.white70,
                                              ),
                                            ),
                                            const Text(
                                              'Max',
                                              style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          children: [
                                            Text(
                                              '${_havaData!['bosim'] ?? "--"} hPa',
                                              style: const TextStyle(
                                                color: Colors.white70,
                                              ),
                                            ),
                                            const Text(
                                              'Bosim',
                                              style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        // Prognoz
                        Text(
                          '5-kunlik prognoz',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 12),
                        if (_prognozData != null) ...
                          [
                            SizedBox(
                              height: 150,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: (_prognozData!['prognozlar'] as List<dynamic>)
                                    .map(
                                      (prognoz) => Card(
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                prognoz['vaqt']?.split(' ')[1] ?? '--',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                _iconlarni_ol(
                                                  prognoz['holat'] ?? '',
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 32,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                '${prognoz['temperatura']?.toStringAsFixed(0) ?? "--"}°',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${prognoz['shamol_tez']?.toStringAsFixed(1) ?? "--"} m/s',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ],
                      ],
                    ),
                  ),
                ),
    );
  }
}
