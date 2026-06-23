import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/config_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _controller = TextEditingController();
  String? _savedMessage;

  @override
  void initState() {
    super.initState();
    _controller.text = ApiService.baseUrl;
  }

  Future<void> _save() async {
    final url = _controller.text.trim();
    await ConfigService.setBaseUrl(url);
    ApiService.baseUrl = url;
    setState(() => _savedMessage = "Adresse enregistrée !");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Paramètres")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Adresse de l'API backend (ex: http://10.0.2.2:8081/api pour l'émulateur, ou http://192.168.x.x:8081/api pour un téléphone physique sur le même réseau que le serveur)",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(labelText: "Base URL", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _save, child: const Text("Enregistrer")),
            if (_savedMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(_savedMessage!, style: const TextStyle(color: Colors.green)),
              ),
          ],
        ),
      ),
    );
  }
}