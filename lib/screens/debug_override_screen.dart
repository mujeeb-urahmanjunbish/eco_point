import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class DebugOverrideScreen extends StatefulWidget {
  const DebugOverrideScreen({super.key});

  @override
  State<DebugOverrideScreen> createState() => _DebugOverrideScreenState();
}

class _DebugOverrideScreenState extends State<DebugOverrideScreen> {
  final _controller = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill with currently resolved baseUrl (if any)
    ApiService.baseUrl.then((v) => _controller.text = v);
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();
    return Scaffold(
      appBar: AppBar(title: const Text('Debug: Server Override')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            const Text('Enter full API base URL (e.g. http://192.168.1.100:5000/api)'),
            const SizedBox(height: 8),
            TextField(controller: _controller, decoration: const InputDecoration(border: OutlineInputBorder())),
            const SizedBox(height: 12),
            Row(children: [
              ElevatedButton(
                onPressed: _saving ? null : () async {
                  setState(() => _saving = true);
                  await ApiService.setLocalOverride(_controller.text.trim());
                  setState(() => _saving = false);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved override. Restart app or re-open screen.')));
                },
                child: const Text('Save Override')
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                onPressed: _saving ? null : () async {
                  setState(() => _saving = true);
                  await ApiService.clearLocalOverride();
                  setState(() => _saving = false);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cleared override.')));
                },
                child: const Text('Clear')
              )
            ])
          ],
        ),
      ),
    );
  }
}
