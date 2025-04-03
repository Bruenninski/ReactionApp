import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import "package:reaction_pro_prototype/AbstractGameClass.dart";

class TrafficLightGame extends Abstractgameclass {
  const TrafficLightGame({Key? key, required super.configData, required super.callbackWhenDone}) : super(key: key);

  @override
  State<TrafficLightGame> createState() => _TrafficLight3State();
}

class _TrafficLight3State extends State<TrafficLightGame> {
  // Mögliche Farben, wenn „aktiv“
  final List<Color> _activeColors = [
    Colors.red,
    Colors.yellow,
    Colors.green,
  ];

  // Aktuelle Farben der drei Kreise (oben, mitte, unten).
  // Starten alle mit grau
  final List<Color> _circleColors = [
    Colors.grey, // top
    Colors.grey, // middle
    Colors.grey, // bottom
  ];

  // Timer, der alle X ms (500..2000) Umschaltet
  Timer? _colorTimer;

  // Startzeit, wenn ein Kreis GRÜN wurde
  DateTime? _greenStartTime;

  // Fehlversuche
  int _wrongTaps = 0;

  // Letzte Reaktionszeit
  int? _lastReactionMs;
  int runs = 0;
  Map<String, int> singleRuns={};

  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _scheduleNextColorChange();
  }

  @override
  void dispose() {
    _colorTimer?.cancel();
    super.dispose();
  }

  /// Plant einen Farbwechsel in 500..2000 ms
  void _scheduleNextColorChange() {
    final ms = 500 + _random.nextInt(1500); // 500..2000
    _colorTimer = Timer(Duration(milliseconds: ms), _changeOneCircle);
  }

  /// Wechselt zufällig: welcher der 3 Kreise (0=top,1=middle,2=bottom)
  /// und mit welcher der 3 Farben (rot,gelb,grün)
  void _changeOneCircle() {
    // 1) Wähle zufällig eine Position (0..2)
    final pos = _random.nextInt(3);
    // 2) Wähle eine Farbe aus rot,yellow,green
    final color = _activeColors[_random.nextInt(_activeColors.length)];

    setState(() {
      // Alle Kreise erst mal wieder grau
      for (int i = 0; i < _circleColors.length; i++) {
        _circleColors[i] = Colors.grey;
      }
      // Dann setze den gewählten Kreis auf die gewählte Farbe
      _circleColors[pos] = color;

      // Wenn color == green, merke Zeit
      if (color == Colors.green) {
        _greenStartTime = DateTime.now();
      } else {
        _greenStartTime = null;
      }
    });

    // Danach wieder neuen Timer
    _scheduleNextColorChange();
  }

  void gameEnd(){
    Map<String, int> score = Map();
    
    score["wrong taps"] = _wrongTaps;
    score.addAll(singleRuns);
    widget.callbackWhenDone(score);
  }

  /// Wird aufgerufen, wenn man einen Kreis tappt (pos=0,1,2)
  void _onTapCircle(int pos) {
    // Prüfen ob der Kreis an dieser Position == green ist
    if (_circleColors[pos] == Colors.green) {
      // => Reaktionszeit
      if (_greenStartTime != null) {
        final now = DateTime.now();
        final diff = now.difference(_greenStartTime!).inMilliseconds;
        runs++;
        singleRuns["run $runs"]=diff;
        setState(() {
          _lastReactionMs = diff;
        });
        if(runs >= (widget.configData["runs"] as int)){
          gameEnd();
        }
      }
    } else {
      // Falsch
      setState(() {
        _wrongTaps++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // 3 Kreise in einer Column
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Reaction Pro\n3-Kreise Ampel'),
        centerTitle: true,
        backgroundColor: Colors.black,
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 1) Oberer Kreis
              GestureDetector(
                onTap: () => _onTapCircle(0),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _circleColors[0],
                    border: Border.all(color: Colors.grey, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2) Mittlerer Kreis
              GestureDetector(
                onTap: () => _onTapCircle(1),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _circleColors[1],
                    border: Border.all(color: Colors.grey, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3) Unterer Kreis
              GestureDetector(
                onTap: () => _onTapCircle(2),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _circleColors[2],
                    border: Border.all(color: Colors.grey, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Infozeilen
              if (_lastReactionMs != null)
                Text(
                  'Reaktionszeit: $_lastReactionMs ms',
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                ),
              const SizedBox(height: 8),
              Text(
                'Fehlversuche: $_wrongTaps',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
