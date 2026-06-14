import 'package:flutter/material.dart';
import '../services/api.dart';

class CoachPage extends StatefulWidget {
  const CoachPage({Key? key}) : super(key: key);

  @override
  State<CoachPage> createState() => _CoachPageState();
}

class _CoachPageState extends State<CoachPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _loading = false;

  Future<void> _sendMessage() async {
    final xabar = _controller.text.trim();
    if (xabar.isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'text': xabar});
      _loading = true;
    });
    _controller.clear();

    try {
      final javob = await ApiService.chat(xabar);
      setState(() {
        _messages.add({'role': 'coach', 'text': javob});
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Xato: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: _messages.isEmpty
            ? const Center(
                child: Text('Nutrition coach bilan suhbatlash uchun xabar yozing'),
              )
            : ListView(
                reverse: true,
                children: _messages.reversed
                  .map((msg) => Padding(
                    padding: const EdgeInsets.all(12),
                    child: Align(
                      alignment: msg['role'] == 'user'
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: msg['role'] == 'user'
                            ? Colors.green
                            : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          msg['text'] ?? '',
                          style: TextStyle(
                            color: msg['role'] == 'user'
                              ? Colors.white
                              : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ))
                  .toList(),
              ),
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(8),
            child: CircularProgressIndicator(),
          ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: 'Savoling...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FloatingActionButton(
                onPressed: _loading ? null : _sendMessage,
                child: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
