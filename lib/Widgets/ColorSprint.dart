import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import "package:reaction_pro_prototype/AbstractGameClass.dart";

class ColorSprintGame extends Abstractgameclass {
  const ColorSprintGame({Key? key, required super.configData, required super.callbackWhenDone}) : super(key: key);

  @override
  State<ColorSprintGame> createState() => _ColorSprintGameState();
}

class _ColorSprintGameState extends State<ColorSprintGame> {
  final Random _random = Random();

  // Alle verfügbaren Farben (z. B. 6)
  final List<Color> _availableColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.white,
    Colors.cyan,
  ];

  // 1..4 Ziel-Farben
  late List<Color> _targetColors;

  // Liste aktiver Kreise
  final List<_ColorCircle> _circles = [];

  // Wie viele Kreise generieren wir pro Runde?
  final int _circlesPerRound = 12;

  // Fehlversuche
  int _wrongTaps = 0;
  // Score = Anzahl richtig getappter Kreise
  int _score = 0;

  // 30s Timer
  Timer? _gameTimer;
  int _timeLeft = 30; // in Sekunden

  // Screen Size
  double _screenWidth = 0;
  double _screenHeight = 0;

  @override
  void initState() {
    super.initState();
    _timeLeft = widget.configData["gametime"] as int;

    // Bestimme zufällig 1..4 Ziel-Farben
    final int colorCount = widget.configData["colorcount"] as int;
    // Mische _availableColors
    List<Color> shuffled = [..._availableColors]..shuffle(_random);
    _targetColors = shuffled.take(colorCount).toList();

    // Start 30s Timer
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _timeLeft--;
        if (_timeLeft <= 0) {
          // Zeit abgelaufen -> Spiel Ende
          _gameTimer?.cancel();
          // Hier könntest du callbackWhenDone(score, wrongTaps) aufrufen
          // oder nur ein AlertDialog
          gameEnd();
        }
      });
    });
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    super.dispose();
  }

  void gameEnd(){
    Map<String, int> score = Map();
    
    score["wrong taps"] = _wrongTaps;
    score["right circles"] = _score;
    widget.callbackWhenDone(score);
  }

  @override
  Widget build(BuildContext context) {
    // Ermitteln der Screen-Größe
    final size = MediaQuery.of(context).size;
    _screenWidth = size.width;
    _screenHeight = size.height;

    // Falls wir noch keine Kreise haben, generieren wir die "Start-Runde"
    if (_circles.isEmpty) {
      _generateCircles(_circlesPerRound);
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Reaction Pro\nFarbsprint  '),
            // Zeige die Ziel-Farben
            for (var c in _targetColors)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.yellowAccent, width: 1),
                  ),
                ),
              )
          ],
        ),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Kreise als Positioned
            ..._circles.map((circle) {
              return Positioned(
                left: circle.x - circle.radius,
                top: circle.y - circle.radius,
                child: GestureDetector(
                  onTapDown: (_) => _onTapCircle(circle),
                  child: Container(
                    width: circle.radius * 2,
                    height: circle.radius * 2,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: circle.color,
                      border: Border.all(color: Colors.grey, width: 2),
                    ),
                  ),
                ),
              );
            }).toList(),

            // Info unten
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Text(
                    'Zeit: $_timeLeft s',
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Score: $_score  |  Falsche Taps: $_wrongTaps',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  /// Generiert [count] Kreise an zufälligen Positionen. 
  /// Overlap vermeiden, wie vorher.
  void _generateCircles(int count) {
    _circles.clear();
    final double minRadius = 20;
    final double maxRadius = 35;
    int attempts = 0;

    while (_circles.length < count && attempts < count * 50) {
      attempts++;
      final radius = minRadius + _random.nextDouble() * (maxRadius - minRadius);
      final color = _availableColors[_random.nextInt(_availableColors.length)];
      final x = radius + _random.nextDouble() * (_screenWidth - 2 * radius);
      final y = 120 + radius + _random.nextDouble() * (_screenHeight - 200 - 2 * radius);

      bool overlap = false;
      for (var c in _circles) {
        final dx = c.x - x;
        final dy = c.y - y;
        final dist = sqrt(dx * dx + dy * dy);
        if (dist < (c.radius + radius + 2)) {
          overlap = true;
          break;
        }
      }
      if (!overlap) {
        _circles.add(_ColorCircle(x: x, y: y, radius: radius, color: color));
      }
    }
  }

  /// Beim Tippen auf einen Kreis:
  /// - wenn color in _targetColors => remove circle, score++
  /// - sonst => _wrongTaps++
  /// Wenn alle target-Kreise entfernt => neue generieren
  void _onTapCircle(_ColorCircle circle) {
    setState(() {
      if (_targetColors.contains(circle.color)) {
        // richtiger Tap
        _circles.remove(circle);
        _score++;
        // Prüfen, ob noch irgendein Kreis existiert, der in den Target-Farben ist
        bool anyTargetLeft = _circles.any((c) => _targetColors.contains(c.color));
        if (!anyTargetLeft) {
          // => Alle entfernen, neu generieren
          int oldLen = _circles.length; // z. B. wieviele "Nicht-Target" existieren
          _circles.clear();
          _generateCircles(_circlesPerRound);
        }
      } else {
        // falsch
        _wrongTaps++;
      }
    });
  }
}

class _ColorCircle {
  final double x;
  final double y;
  final double radius;
  final Color color;

  _ColorCircle({
    required this.x,
    required this.y,
    required this.radius,
    required this.color,
  });
}
