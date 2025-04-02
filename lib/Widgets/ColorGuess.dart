import 'dart:math';
import 'package:flutter/material.dart';
import "package:reaction_pro_prototype/AbstractGameClass.dart";
import 'package:reaction_pro_prototype/reaction_pro_constants.dart';

class ColorGuess extends Abstractgameclass {
  const ColorGuess({Key? key, required super.configData, required super.callbackWhenDone}) : super(key: key);

  @override
  State<ColorGuess> createState() => _ColorGuessState();
}

class _ColorGuessState extends State<ColorGuess> {
  // 6 Farben für Ziel und Kreise
  List<Color> _availableColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.yellow,
    Colors.grey, // Oder purple, was du willst
  ];

  // Ziel-Farbe oben
  late Color _targetColor;

  // Liste von Kreisen
  final List<_ColorCircle> _circles = [];

  // Anzahl Fehltaps
  int _wrongTaps = 0;

  // Letzte gemessene Reaktionszeit
  int? _reactionTimeMs;

  // Zeit, wann wir das Layout fertig hatten
  DateTime? _startTime;

  // Screen-Size
  double _screenWidth = 0;
  double _screenHeight = 0;

  int runs = 0;
  Map<String, int> singleRuns={};

  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    // Wähle Ziel-Farbe
    _targetColor = _availableColors[_random.nextInt(_availableColors.length)];
    // Kreise werden in build() -> after layout? 
    // Wir wollen sie eigentlich erst generieren, wenn wir die Screen-Größe kennen.
    // -> Wir machen es in build, aber einmalig. => Ein Trick: after layout
    // Oder wir warten auf postFrameCallback. Siehe unten.
  }

  @override
  Widget build(BuildContext context) {
    // Bestimme Screen-Größe
    final size = MediaQuery.of(context).size;
    _screenWidth = size.width;
    _screenHeight = size.height;

    // Falls wir noch keine Kreise haben -> Generiere 
    if (_circles.isEmpty) {
      _generateCircles(12); // z.B. 12 Kreise
      _startTime = DateTime.now();
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Row(
          children: [
            const Text(
              'Reaction Pro\nFarbtipp',
              textAlign: TextAlign.left,
            ),
            
            // Zeige die Ziel-Farbe im AppBar als kleiner Kreis
            Center(child: 
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: _targetColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.yellowAccent, width: 1),
                ),
              )
            ,)
            
          ],
        ),
        backgroundColor: Colors.black,
        centerTitle: false,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Alle Kreise als Positioned
            ..._circles.map((circle) {
              return Positioned(
                left: circle.x - circle.radius,
                top: circle.y - circle.radius,
                child: GestureDetector(
                  onTapDown: (_) => _onCircleTap(circle),
                  child: Container(
                    width: circle.radius * 2,
                    height: circle.radius * 2,
                    decoration: BoxDecoration(
                      color: circle.color,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              );
            }).toList(),
            // Unten Info-Panel
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  if (_reactionTimeMs != null)
                    Text(
                      'Reaktionszeit: $_reactionTimeMs ms',
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    'Falsche Taps: $_wrongTaps',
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

  void gameEnd(){
    Map<String, int> score = Map();
    
    score["wrong taps"] = _wrongTaps;
    score.addAll(singleRuns);
    widget.callbackWhenDone(score);
  }

  /// Generiert [count] Kreise, die sich nicht überlappen
  void _generateCircles(int count) {
    // Leer machen falls das Widget öfter neu gebaut wird
    _circles.clear();

    final double minRadius = 20;
    final double maxRadius = 35;

    // Versuche [count] Kreise zu platzieren
    int attempts = 0;
    Color color = ReactionProConstants.commandColor; // initial value will be overwritten
    double x = 0;
    double y = 0;
    final radius = maxRadius;
    color =_targetColor;
    x = radius + _random.nextDouble() * (_screenWidth - 2 * radius);
    y = 120 + radius + _random.nextDouble() * (_screenHeight - 200 - 2 * radius);
    _circles.add(_ColorCircle(x: x, y: y, radius: radius, color: color));
      while (_circles.length < count && attempts < count * 50) {
        attempts++;
       //minRadius + _random.nextDouble() * (maxRadius - minRadius);
      bool overlap = false;
      
      
      do {
        color = _availableColors[_random.nextInt(_availableColors.length)];
      }while (color == _targetColor);
      x = radius + _random.nextDouble() * (_screenWidth - 2 * radius);
      y = 120 + radius + _random.nextDouble() * (_screenHeight - 200 - 2 * radius);
      // -> 120 offset for appBar region, 200 at bottom maybe?

      // Check Overlap
      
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

  void _onCircleTap(_ColorCircle circle) {
    // Check if color matches _targetColor
    if (circle.color == _targetColor) {
      // Richtig => Reaktionszeit
      if (_startTime != null) {
        final now = DateTime.now();
        final diff = now.difference(_startTime!).inMilliseconds;
        runs++;
        singleRuns["run $runs"]=diff;
        setState(() {
          _reactionTimeMs = diff;
          _generateCircles(12);
        });
        if(runs >= (widget.configData["runs"] as int)){
          gameEnd();
        }
      }
      
    } else {
      // Falsch => _wrongTaps++
      setState(() {
        _wrongTaps++;
      });
      
    }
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
