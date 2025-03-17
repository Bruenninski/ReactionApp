import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:reaction_pro_prototype/AbstractGameClass.dart';
import 'package:reaction_pro_prototype/reaction_pro_constants.dart';

class FallingDots extends Abstractgameclass {
  const FallingDots({Key? key, required super.configData, required super.callbackWhenDone}) : super(key: key);

  @override
  State<FallingDots> createState() => _FallingDotsState();
}

class _FallingDotsState extends State<FallingDots>
    with SingleTickerProviderStateMixin {
  // Liste der Kreise
  final List<FallingCircle> _circles = [];
  final Random _random = Random();
  int fallen = 0;
  int catched = 0;
  int taps = 0;

  late AnimationController _controller;
  Timer? _spawnTimer;
  int runtime = 120;
  double avgDotSize = 30.0;

  @override
  void initState() {

    runtime = widget.configData["playtime in seconds"] as int;
    avgDotSize = (widget.configData["average dot size"] as int).toDouble();

    super.initState();
    // 1. AnimationController für flüssige Updates (60 FPS)
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: runtime), // Lange Dauer, wir steuern manuell
    )..addListener(_updateCircles); // Bei jedem Frame => _updateCircles()
    _controller.forward();

    _controller.addStatusListener((status){
      if(AnimationStatus.completed == _controller.status){
        Map<String, int> score = Map<String, int>();
        score["fallen"] = fallen;
        score["catched"] = catched;
        score["taps"] = taps;
        widget.callbackWhenDone(score);
      }
      
      });

    // 2. Alle x Millisekunden einen neuen Kreis spawnen
    _spawnTimer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (!_controller.isCompleted && (_controller.lastElapsedDuration?.inSeconds ?? 0) < (runtime - 3 ))
        _spawnCircle();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _spawnTimer?.cancel();
    super.dispose();
  }

  void _spawnCircle() {
    final radius = avgDotSize + _random.nextDouble() * 20.0; // 20..40
    final newCircle = FallingCircle(
      x: 0, // Füllwert; ermitteln wir erst nach Layout
      y: -radius, // Start außerhalb des Bildschirms
      radius: radius,
      speed: 5, // 50..200 px/s
      color: Colors.primaries[_random.nextInt(Colors.primaries.length)],
    );
    setState(() {
      _circles.add(newCircle);
      fallen++;
    });
  }

  // Diese Methode wird jedes Frame aufgerufen
  void _updateCircles() {
    final t_adjust = _controller.lastElapsedDuration != null
        ? 1 + _controller.lastElapsedDuration!.inMilliseconds / 100000.0
        : 1.0;

    // Bewege alle Kreise
    setState(() {
      for (var circle in _circles) {
        circle.y += circle.speed * t_adjust; // Position = Position + v * t
      }
      // Entferne Kreise, die unterhalb des Bildschirms sind
      _circles.removeWhere((c) => c.y - c.radius > _screenHeight);
    });    
  }

  double _screenWidth = 0;
  double _screenHeight = 0;

  @override
  Widget build(BuildContext context) {
    // Bildschirmgröße nur einmal abfragen
    final size = MediaQuery.of(context).size;
    _screenWidth = size.width;
    _screenHeight = size.height;

    // Damit neu gespawnte Kreise eine zufällige X-Position bekommen
    for (var circle in _circles) {
      if (circle.x == 0) {
        circle.x = _random.nextDouble() * (_screenWidth - circle.radius * 2)
                   + circle.radius;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("falling dots fallen:${fallen} catched: ${catched} accuracy:${catched/taps.toDouble()}"),
      ),
      backgroundColor: ReactionProConstants.backgroundColor,
      body: GestureDetector(
        onTapDown: (details) => _handleTapDown(details),
        child: CustomPaint(
          painter: FallingCirclesPainter(_circles),
          child: Container(),
        ),
      ),
    );
  }

  void _handleTapDown(TapDownDetails details) {
    final offset = details.localPosition;
    setState(() {
      // Prüfe, ob der Tap in Reichweite irgendeines Kreises ist
      int oldAmount = _circles.length;
      _circles.removeWhere((circle) {
        final dx = circle.x - offset.dx;
        final dy = circle.y - offset.dy;
        final dist = sqrt(dx * dx + dy * dy);
        return dist <= circle.radius;
      });
      if (oldAmount >_circles.length)
      {
        catched++;
      }
      taps++;
    });
  }
}

// Datenklasse für einen fallenden Kreis
class FallingCircle {
  double x;
  double y;
  final double radius;
  final double speed; // px pro Sekunde
  final Color color;

  FallingCircle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.color,
  });
}

// Painter, der alle Kreise zeichnet
class FallingCirclesPainter extends CustomPainter {
  final List<FallingCircle> circles;

  FallingCirclesPainter(this.circles);

  @override
  void paint(Canvas canvas, Size size) {
    for (var circle in circles) {
      final paint = Paint()
        ..color = circle.color
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(circle.x, circle.y), circle.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant FallingCirclesPainter oldDelegate) => true;
}
