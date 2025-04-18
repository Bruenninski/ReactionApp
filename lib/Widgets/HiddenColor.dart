import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:reaction_pro_prototype/AbstractGameClass.dart';

class HiddenColor extends Abstractgameclass {
  const HiddenColor({Key? key, required super.configData, required super.callbackWhenDone}) : super(key: key);

  @override
  State<HiddenColor> createState() => _HiddenColorState();
}

class _HiddenColorState extends State<HiddenColor> {
  // Die Farben, aus denen gewählt wird
  final List<Color> _colors = [
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.orange,
    Colors.purple,
    Colors.yellow,
    Colors.cyan,
    Colors.grey,
  ];

  // Große Kreis
  late Color _currentBigColor;
  late Color _firstBigColor;

  // Timer und Zähler für die Farbwechsel-Phase
  Timer? _bigTimer;
  late int _changesToDo;
  int _changesDone = 0;

  // Scatter-Phase
  bool _scatterPhase = false;
  late DateTime _scatterStartTime;
  int _wrongTaps = 0;
  int? _reactionMs;

  // Für das Scatter-Layout
  late List<_Tile> _tiles;
  final Random _rnd = Random();
  double _width = 0, _height = 0;

  @override
  void initState() {
    super.initState();
    _startBigPhase();
  }

  void _startBigPhase() {
    // 1) Erst-Farbe bestimmen
    _currentBigColor = _colors[_rnd.nextInt(_colors.length)];
    _firstBigColor = _currentBigColor;

    // 2) Zufällig 5..15 Wechsel
    _changesToDo = (widget.configData["average color changes"] as int) + _rnd.nextInt((widget.configData["variance of changes"] as int)); // 5 bis 15
    _changesDone = 0;
    _scatterPhase = false;
    _reactionMs = null;
    _wrongTaps = 0;

    // 3) Timer-Loop starten
    _scheduleNextBigChange();
    setState(() {});
  }

  void _scheduleNextBigChange() {
    final ms = 500 + _rnd.nextInt(1000); // 500..1500 ms
    _bigTimer?.cancel();
    _bigTimer = Timer(Duration(milliseconds: ms), () {
      // Neue Farbe auswählen (andere als gerade)
      Color next;
      do {
        next = _colors[_rnd.nextInt(_colors.length)];
      } while (next == _currentBigColor);
      _currentBigColor = next;
      _changesDone++;
      if (_changesDone >= _changesToDo) {
        // Wechselphase beendet
        _enterScatterPhase();
      } else {
        // Nächsten Wechsel planen
        _scheduleNextBigChange();
      }
      setState(() {});
    });
  }

  void _enterScatterPhase() {
    _bigTimer?.cancel();
    _scatterPhase = true;
    _tiles = [];
    _generateTiles();               // Scatter-Data vorbereiten
    _scatterStartTime = DateTime.now();
    setState(() {});
  }

  void _generateTiles() {
    // Wir legen _colors.length Paare an? Oder feste Anzahl?
    // Hier: genau so viele Tiles wie Farben
    final total = _colors.length;
    // Zuerst jeweils ein Tile pro Farbe
    _tiles = _colors.map((c) => _Tile(color: c)).toList();
    // Dann mischen
    _tiles.shuffle(_rnd);

    // Jetzt Positionen zufällig ohne Überlappung
    const minR = 20.0, maxR = 20.0;
    final placed = <_Tile>[];
    for (var tile in _tiles) {
      for (int attempt = 0; attempt < 200; attempt++) {
        final r = minR + _rnd.nextDouble()*(maxR-minR);
        final x = r + _rnd.nextDouble()*(_width - 2*r);
        final y = r + _rnd.nextDouble()*(_height - 2*r - 100) + 100; 
        // 100px Platz oben für AppBar etc

        // Check overlap
        bool ok = true;
        for (var o in placed) {
          final dx = o.x! - x, dy = o.y! - y;
          if (sqrt(dx*dx + dy*dy) < ((o.radius as double) + r + 4)) {
            ok = false; break;
          }
        }
        if (ok) {
          tile
            ..x = x
            ..y = y
            ..radius = r;
          placed.add(tile);
          break;
        }
      }
    }
  }

  void _onTileTap(int idx) {
    final t = _tiles[idx];
    if (!_scatterPhase) return;
    // Nur einmal wertend
    if (t.matched) return;

    setState(() {
      if (t.color == _firstBigColor) {
        // Treffer: Reaktionszeit
        final now = DateTime.now();
        _reactionMs = now.difference(_scatterStartTime).inMilliseconds;
        t.matched = true;
        Map<String, int> score = Map();
        score["wrong taps"] = _wrongTaps;
        score["reaction time"] = _reactionMs as int;
        widget.callbackWhenDone(score);
      } else {
        _wrongTaps++;
      }
    });
  }

  @override
  void dispose() {
    _bigTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (ctx, cons) {
        _width = cons.maxWidth;
        _height = cons.maxHeight;
        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            centerTitle: true,
            title: Text(
              'Reaction Pro\nVersteckte Farbe',
              textAlign: TextAlign.center,
            ),
          ),
          body: Stack(
            children: [
              if (!_scatterPhase)
              // Großer Kreis oben mittig
              Positioned(
                top: 80,
                left: _width/2 - 80,
                child: Container(
                  width: 160, height: 160,
                  decoration: BoxDecoration(
                    color: _currentBigColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey, width: 4),
                  ),
                ),
              ),

              if (_scatterPhase) ..._tiles.asMap().entries.map((e) {
                final i = e.key, tile = e.value;
                return Positioned(
                  left: tile.x! - tile.radius!,
                  top: tile.y! - tile.radius!,
                  child: GestureDetector(
                    onTap: () => _onTileTap(i),
                    child: Opacity(
                      opacity: tile.matched ? 0.3 : 1.0,
                      child: Container(
                        width: tile.radius!*2,
                        height: tile.radius!*2,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: tile.color,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ),
                );
              }),

              // Info unten
              if (_scatterPhase)
                Positioned(
                  bottom: 24, left: 0, right: 0,
                  child: Column(
                    children: [
                      if (_reactionMs != null)
                        Text(
                          'Reaktionszeit: ${_reactionMs}ms',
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
            ],
          ),
        );
      },
    );
  }
}

class _Tile {
  final Color color;
  double? x, y, radius;
  bool matched = false;
  _Tile({required this.color});
}
