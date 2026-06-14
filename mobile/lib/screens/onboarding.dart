import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final yosh = TextEditingController();
  final vazn = TextEditingController();
  final boy = TextEditingController();
  
  String jins = 'erkak';
  String maqsad = 'ozaytirish';
  bool yuklanmoqda = false;

  Future<void> _saqlash() async {
    if (_formKey.currentState!.validate()) {
      setState(() => yuklanmoqda = true);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('yosh', yosh.text);
      await prefs.setString('vazn', vazn.text);
      await prefs.setString('boy', boy.text);
      await prefs.setString('jins', jins);
      await prefs.setString('maqsad', maqsad);
      
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil sozlamasi')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                'Sizning ma\'lumotlaringizni kiriting',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 30),
              TextFormField(
                controller: yosh,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Yosh',
                  prefixIcon: Icon(Icons.cake),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Majburiy' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: vazn,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Vazn (kg)',
                  prefixIcon: Icon(Icons.scale),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Majburiy' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: boy,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Bo\'y (sm)',
                  prefixIcon: Icon(Icons.height),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Majburiy' : null,
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: jins,
                decoration: const InputDecoration(
                  labelText: 'Jins',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(value: 'erkak', child: const Text('Erkak')),
                  DropdownMenuItem(value: 'ayol', child: const Text('Ayol')),
                ],
                onChanged: (v) => setState(() => jins = v ?? 'erkak'),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: maqsad,
                decoration: const InputDecoration(
                  labelText: 'Maqsad',
                  prefixIcon: Icon(Icons.target),
                  border: OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(value: 'ozaytirish', child: const Text('Vazn ozaytirish')),
                  DropdownMenuItem(value: 'oshirish', child: const Text('Vazn oshirish')),
                ],
                onChanged: (v) => setState(() => maqsad = v ?? 'ozaytirish'),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: yuklanmoqda ? null : _saqlash,
                child: yuklanmoqda
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Davom etish'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
