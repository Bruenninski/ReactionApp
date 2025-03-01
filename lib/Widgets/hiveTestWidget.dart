

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';


class Hivetestwidget extends StatefulWidget {
  const Hivetestwidget({Key? key}) : super(key: key);

  @override
  State<Hivetestwidget> createState() => _SimpleInputDisplayPageState();
}

class _SimpleInputDisplayPageState extends State<Hivetestwidget> {
  final _controller = TextEditingController();
  late Box<String> _testHiveBox;
  String? _currentValue = '';

  @override
  void initState() {
    super.initState();
     Hive.openBox<String>('TestHiveBox');
    _testHiveBox = Hive.box<String>('TestHiveBox');

    // Beim Start: aktuellen Wert aus der Box laden (ggf. leer)
    _currentValue = _testHiveBox.get('testKey', defaultValue: 'default value') as String;

    // 3) Auf Veränderungen an diesem Key lauschen
    _testHiveBox.watch(key: 'testKey').listen((event) {
      setState(() {
        // Falls event.value null ist, nimm leere Zeichenkette
        _currentValue = event.value ?? '';
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _saveValueToHive() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      // 4) Wert in Hive speichern
      _testHiveBox.put('testKey', text);

      // Optional: Eingabefeld leeren
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Hive-Eingabe & Anzeige')),
      backgroundColor: const Color(0xFF2F2F2F),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Eingabefeld
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Gib etwas ein',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Button zum Speichern
            ElevatedButton(
              onPressed: _saveValueToHive,
              child: const Text('Speichern'),
            ),
            const SizedBox(height: 24),

            // Anzeige des aktuellen Werts
            Text(
              'Gespeicherter Wert:',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _currentValue as String,
              style: const TextStyle(fontSize: 20, color: Colors.orange),
            ),
          ],
        ),
      ),
    );
  }
}