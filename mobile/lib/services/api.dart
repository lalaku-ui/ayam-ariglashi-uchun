import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Agar localhost yoki emulator: 10.0.2.2:8000
  // Agar real device: 192.168.x.x:8000 (backend machineningiz IP)
  static const String baseUrl = 'http://10.0.2.2:8000';

  static Future<Map<String, dynamic>> uploadMeal(File image) async {
    try {
      final uri = Uri.parse('$baseUrl/meals/upload');
      final request = http.MultipartRequest('POST', uri);
      request.files.add(
        await http.MultipartFile.fromPath('image', image.path),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Upload xato: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API xatosi: $e');
    }
  }

  static Future<String> chat(String message) async {
    try {
      final uri = Uri.parse('$baseUrl/chat');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'foydalanuvchi_id': 'test-user',
          'xabar': message,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        return data['javob'] as String? ?? 'Javob yo\'q';
      } else {
        throw Exception('Chat xato: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Chat API xatosi: $e');
    }
  }

  static Future<Map<String, dynamic>> havaOlish(double lat, double lon) async {
    try {
      final uri = Uri.parse('$baseUrl/weather/current')
          .replace(queryParameters: {'lat': '$lat', 'lon': '$lon'});
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Hava ma\'lumotlari xatosi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Hava API xatosi: $e');
    }
  }

  static Future<Map<String, dynamic>> prognozOlish(double lat, double lon) async {
    try {
      final uri = Uri.parse('$baseUrl/weather/forecast')
          .replace(queryParameters: {'lat': '$lat', 'lon': '$lon'});
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Prognoz xatosi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Prognoz API xatosi: $e');
    }
  }
}
