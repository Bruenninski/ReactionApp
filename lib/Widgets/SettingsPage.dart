import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:reaction_pro_prototype/SettingsRange.dart';
import 'package:reaction_pro_prototype/reaction_pro_constants.dart';



/// Dynamisches Einstellungs-Widget, das eine Hive-Box selbst öffnet.
class SettingsPage extends StatefulWidget {
  final String gameName;
  final String hiveBoxName;
  final Map<String, SettingRange> settingMap;
  final void Function(Map<String, int>) settingsCallback;

  /// Schickt die finalen Werte via Navigator.pop(...) zurück,
  /// wenn man auf OK klickt.
  const SettingsPage({
    Key? key,
    required this.gameName,
    required this.hiveBoxName,
    required this.settingMap,
    required this.settingsCallback
  }) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Box? _box;  // Hier speichern wir nach dem Öffnen die Hive-Box
  Map<String, int>? _currentValues; // Erst verfügbar, wenn Box geladen ist

  @override
  void initState() {
    super.initState();
    _openHiveBox();
  }

  /// Methode, um die Box asynchron zu öffnen
  Future<void> _openHiveBox() async {
    final box = await Hive.openBox(widget.hiveBoxName);
    // Box ist offen -> nun Werte laden oder defaults verwenden
    final Map<String, int> loadedValues = {};
    for (var entry in widget.settingMap.entries) {
      final key = entry.key;
      final range = entry.value;
      final hiveVal = box.get(key, defaultValue: range.defaultValue);
      // falls der gespeicherte Wert kein int ist, fallback = defaultValue
      loadedValues[key] = hiveVal is int ? hiveVal : range.defaultValue;
    }
    setState(() {
      _box = box;
      _currentValues = loadedValues;
    });
  }

  void _onOkPressed() {
    if (_box == null || _currentValues == null) {
      // Sollte nie passieren, aber zur Sicherheit
      widget.settingsCallback(_currentValues as Map<String, int>);
      
    }
    // Speichere alle aktuellen Werte in Hive
    for (var entry in _currentValues!.entries) {
      _box!.put(entry.key, entry.value);
    }
    // Und gib sie zurück an den Caller
    widget.settingsCallback(_currentValues as Map<String, int>);
  }

  @override
  Widget build(BuildContext context) {
    // Falls die Box oder die Werte noch nicht geladen sind -> Ladezustand
    if (_box == null || _currentValues == null) {
      return Scaffold(
        backgroundColor: ReactionProConstants.backgroundColor,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Ansonsten: Normales UI
    return Scaffold(
      backgroundColor: ReactionProConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Reaction Pro\nEinstellungen',
            style: TextStyle(color: ReactionProConstants.commandColor, fontSize: 24)),
        centerTitle: true,
        backgroundColor: ReactionProConstants.backgroundColor,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              // Dein Titel / Logo etc.
              const SizedBox(height: 8),
              Text(
                widget.gameName,
                style: TextStyle(
                  color: ReactionProConstants.whitishTextColor,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Platzhalter "AI Trainer" Icon
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: ReactionProConstants.commandColor,
                ),
                child: const Center(
                  child: Text(
                    'Ai\nTrainer',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ReactionProConstants.darkGrey,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Expanded: Liste aller Slider
              Expanded(
                child: ListView(
                  children: widget.settingMap.entries.map((e) {
                    final key = e.key;
                    final range = e.value;
                    final currentVal = _currentValues![key] ?? range.defaultValue;
                    return _buildSliderItem(key, currentVal, range);
                  }).toList(),
                ),
              ),

              // OK Button
              ElevatedButton(
                onPressed: _onOkPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ReactionProConstants.commandColor,
                  foregroundColor: ReactionProConstants.backgroundColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                ),
                child: const Text('OK'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSliderItem(String key, int value, SettingRange range) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$key: $value',
            style: const TextStyle(color: ReactionProConstants.whitishTextColor),
          ),
          Slider(
            value: value.toDouble(),
            min: range.min.toDouble(),
            max: range.max.toDouble(),
            divisions: range.max - range.min,
            activeColor: ReactionProConstants.commandColor,
            inactiveColor: ReactionProConstants.whitishTextColor,
            label: '$value',
            onChanged: (double newVal) {
              setState(() {
                _currentValues![key] = newVal.round();
              });
            },
          ),
          Container(height: 1, color: ReactionProConstants.whitishTextColor),
        ],
      ),
    );
  }
}
