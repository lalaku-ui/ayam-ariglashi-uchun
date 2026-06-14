import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api.dart';
import 'result.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({Key? key}) : super(key: key);

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  File? _image;
  bool _loading = false;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source);
      
      if (picked == null) return;
      
      setState(() => _image = File(picked.path));
      
      setState(() => _loading = true);
      final result = await ApiService.uploadMeal(_image!);
      setState(() => _loading = false);
      
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(result: result),
          ),
        );
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Xato: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rasm yuklash')),
      body: Center(
        child: _loading
          ? const CircularProgressIndicator()
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_image != null) ...
                  [
                    Image.file(_image!, height: 300),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => _pickImage(ImageSource.camera),
                      child: const Text('Boshqa rasm olish'),
                    ),
                  ]
                else
                  Column(
                    children: [
                      const Icon(Icons.image, size: 80, color: Colors.grey),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.camera),
                        label: const Text('Kameradan olish'),
                        onPressed: () => _pickImage(ImageSource.camera),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.photo),
                        label: const Text('Galereyadon tanlash'),
                        onPressed: () => _pickImage(ImageSource.gallery),
                      ),
                    ],
                  ),
              ],
            ),
      ),
    );
  }
}
