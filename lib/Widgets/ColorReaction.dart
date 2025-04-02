import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:reaction_pro_prototype/AbstractGameClass.dart';

class ColorReaction extends Abstractgameclass {
  const ColorReaction({Key? key, required super.configData, required super.callbackWhenDone}) : super(key: key);

  @override
  State<ColorReaction> createState() => _ColorReactionState();
}

class _ColorReactionState extends State<ColorReaction> {
  // Liste fester Farben (z.B. 6 Farben)
  final List<Color> _availableColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.yellow,
    Colors.purple,
  ];

  // Oben: feste Farbe
  late Color _topCircleColor;

  // Unten: sich ändernde Farbe
  Color _bottomCircleColor = Colors.grey; // Start: neutral

  // Timer, der den Farbwechsel unten steuert
  Timer? _colorTimer;

  // Random-Objekt, um Intervalle und Farben zu wählen
  final Random _random = Random();

  // Zeitstempel, wann die "richtige" Farbe zuletzt gesetzt wurde (um Reaktion zu messen)
  DateTime? _matchColorTime;

  // Anzahl Fehltaps
  int _wrongTaps = 0;
  // Letzte gemessene Reaktionszeit
  int? _lastReactionMs;
  int runs = 0;
  Map<String, int> singleRuns={};


  @override
  void initState() {
    super.initState();
    // 1) Oben: feste Farbe
    _topCircleColor = _availableColors[_random.nextInt(_availableColors.length)];

    // 2) Starte Timer, der alle X ms (500..3000) die Farbe unten neu setzt
    _scheduleNextColorChange();
  }

  @override
  void dispose() {
    _colorTimer?.cancel();
    super.dispose();
  }


  void gameEnd(){
    Map<String, int> score = Map();
    if(_lastReactionMs != null){
        score["reaction time ms"] = _lastReactionMs as int;
    }
    else
    {
       score["reaction time ms"] = 10000;
    }
    score["wrong taps"] = _wrongTaps;
    score.addAll(singleRuns);
    widget.callbackWhenDone(score);
  }

  /// Plant einen Farbwechsel in X ms (500..3000)
  void _scheduleNextColorChange() {
    // Zufälliges Intervall
    final ms = 500 + _random.nextInt(1500); // 500..3000
    _colorTimer = Timer(Duration(milliseconds: ms), _changeBottomColor);
  }

  void _changeBottomColor() {
    // Neue Farbe wählen (ggf. aus demselben Pool)
    final newColor = _availableColors[_random.nextInt(_availableColors.length)];

    setState(() {
      _bottomCircleColor = newColor;
      // Wenn diese Farbe == topCircleColor, merken wir uns die Zeit
      if (newColor == _topCircleColor) {
        _matchColorTime = DateTime.now();
      } else {
        _matchColorTime = null;
      }
    });

    // Nächster Farbwechsel
    _scheduleNextColorChange();
  }

  /// Handler, wenn auf den großen Kreis getappt wird
  void _onTapDown() {
    // Prüfen, ob beide Farben matchen
    if (_bottomCircleColor == _topCircleColor) {
      // RICHTIG -> Reaktionszeit messen
      if (_matchColorTime != null) {
        final now = DateTime.now();
        final diff = now.difference(_matchColorTime!).inMilliseconds;
        setState(() {
          _lastReactionMs = diff;
          runs++;
          singleRuns["run $runs"]=diff;
        });
        if(runs >= (widget.configData["runs"] as int)){
          gameEnd();
        }
        
      }
    } else {
      // FALSCH -> _wrongTaps++
      setState(() {
        _wrongTaps++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Reaction Pro\nFarb-Reaktion'),
        centerTitle: true,
        backgroundColor: Colors.black,
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 1) Oberer kleiner Kreis
            Center(child: 
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: _topCircleColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 2) Unterer großer Kreis
            Center(child: 
              GestureDetector(
                onTapDown: (_) => _onTapDown(),
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: _bottomCircleColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey, width: 4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Infozeile: Letzte Reaktionszeit
            if (_lastReactionMs != null)
              Text(
                'Reaktionszeit: $_lastReactionMs ms',
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            const SizedBox(height: 8),

            // Falsche Taps
            Text(
              'Falsche Taps: $_wrongTaps',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
