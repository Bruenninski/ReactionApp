import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:reaction_pro_prototype/AbstractGameClass.dart';

class ColorMemoryGame extends Abstractgameclass {
  const ColorMemoryGame({Key? key, required super.configData, required super.callbackWhenDone}) : super(key: key);

  @override
  State<ColorMemoryGame> createState() => _ColorMemoryScatterState();
}

class _ColorMemoryScatterState extends State<ColorMemoryGame> {
  static const int _totalTime = 60;         // Gesamtspielzeit
  static const int _initialShowTime = 1;    // Sekunden Preview
  static const int _pairCount = 8;          // Macht 16 Tiles

  final List<Color> _palette = [
    Colors.red, Colors.green, Colors.blue, Colors.orange,
    Colors.purple, Colors.yellow, Colors.cyan, Colors.pink,
  ];

  late List<_Tile> _tiles;
  final Random _rnd = Random();

  Timer? _initialTimer;
  bool _showAll = true;

  Timer? _gameTimer;
  int _timeLeft = _totalTime;

  List<int> _revealed = [];

  // für Scatter‐Layout
  double _width = 0, _height = 0;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    _timeLeft = _totalTime;
    _showAll = true;
    _revealed.clear();

    // Farben für Paare wählen und mixen
    final colors = [..._palette]..shuffle(_rnd);
    final chosen = colors.take(_pairCount).toList();
    _tiles = [
      for (var c in chosen) _Tile(color: c),
      for (var c in chosen) _Tile(color: c),
    ]..shuffle(_rnd);

    // Positionen erst berechnen, wenn Layout bekannt
    // Timer für Preview
    _initialTimer?.cancel();
    _initialTimer = Timer(Duration(seconds: _initialShowTime), () {
      setState(() => _showAll = false);
      _startGameTimer();
    });

    setState(() {}); // initial build
  }

  void _startGameTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        _timeLeft--;
        if (_timeLeft <= 0) {
          Map<String, int> score = Map();
          int counter = 0;
          for(var elem in _tiles){
            if (elem.matched){
              counter++;
            }
            
          }
          score["found"] = (counter / 2).toInt();
          widget.callbackWhenDone(score);
          // hier evtl. callbackWhenDone(...)
        }
      });
    });
  }

  @override
  void dispose() {
    _initialTimer?.cancel();
    _gameTimer?.cancel();
    super.dispose();
  }

  void _onTap(int idx) {
    if (_showAll) return;
    final tile = _tiles[idx];
    if (tile.matched || tile.revealed) return;

    setState(() {
      // Wenn schon 2 aufgedeckt, prüfen und ggf. verdecken
      if (_revealed.length == 2) {
        final a = _revealed[0], b = _revealed[1];
        if (!_tiles[a].matched && !_tiles[b].matched) {
          _tiles[a].revealed = false;
          _tiles[b].revealed = false;
        }
        _revealed.clear();
      }
      // Dieses Tile aufdecken
      tile.revealed = true;
      _revealed.add(idx);
      // Prüfen auf Match
      if (_revealed.length == 2) {
        final a = _revealed[0], b = _revealed[1];
        if (_tiles[a].color == _tiles[b].color) {
          _tiles[a].matched = true;
          _tiles[b].matched = true;

          int counter = 0;
          for(var elem in _tiles){
            if (elem.matched){
              counter++;
            }
            
          }
          if(_tiles.length == counter){
            Map<String, int> score = Map();
          score["found"] = (counter / 2).toInt();
          widget.callbackWhenDone(score);
          }
        }
      }
    });
  }

  /// Positions und Radius für jeden Tile generieren (ohne Überlappung)
  void _generatePositions() {
    const minR = 20.0, maxR = 26.0;
    final placed = <_Tile>[];
    for (var tile in _tiles) {
      bool ok = false;
      for (int attempt = 0; attempt < 200 && !ok; attempt++) {
        final r = minR + _rnd.nextDouble() * (maxR - minR);
        final x = r + _rnd.nextDouble() * (_width - 2 * r);
        final y = r + _rnd.nextDouble() * (_height - 2 * r);
        tile
          ..radius = r
          ..x = x
          ..y = y;
        // overlap?
        ok = placed.every((other) {
          final dx = other.x! - tile.x!;
          final dy = other.y! - tile.y!;
          final dist = sqrt(dx*dx + dy*dy);
          return dist >= ((other.radius as double) + (tile.radius as double) + 4);
        });
      }
      placed.add(tile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, cons) {
      // verfügbare Fläche
      _width = cons.maxWidth;
      _height = cons.maxHeight;
      // Erst wenn Layout bekannt, Positionen generieren
      if (_tiles.any((t) => t.x == null)) {
        _generatePositions();
      }
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          centerTitle: true,
          title: Text(
            'Reaction Pro\nSpeed Memory Farbe  ${_timeLeft.toString().padLeft(2,'0')}',
            textAlign: TextAlign.center,
          ),
        ),
        body: Stack(
          children: [
            for (int i = 0; i < _tiles.length; i++)
              Positioned(
                left: _tiles[i].x! - (_tiles[i].radius as double),
                top: _tiles[i].y! - (_tiles[i].radius as double),
                child: GestureDetector(
                  onTap: () => _onTap(i),
                  child: Container(
                    width: (_tiles[i].radius as double)*2,
                    height: (_tiles[i].radius as double)*2,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (_showAll || _tiles[i].revealed || _tiles[i].matched)
                          ? _tiles[i].color
                          : Colors.grey,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    foregroundDecoration: _tiles[i].matched
                        ? BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            shape: BoxShape.circle)
                        : null,
                  ),
                ),
              ),
          ],
        ),
        /*
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.orange,
          child: const Icon(Icons.refresh),
          onPressed: _startNewGame,
        ),*/
      );
    });
  }
}

class _Tile {
  final Color color;
  double? x, y, radius;
  bool revealed = false, matched = false;
  _Tile({required this.color});
}
