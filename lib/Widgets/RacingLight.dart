import 'dart:async';
import 'dart:ffi';
import 'package:flutter/material.dart';
import 'package:reaction_pro_prototype/AbstractGameClass.dart';
import 'package:reaction_pro_prototype/reaction_pro_constants.dart';

class RacingLightScreen extends Abstractgameclass {
  const RacingLightScreen({Key? key, required super.configData, required super.callbackWhenDone}) : super(key: key);

  @override
  State<RacingLightScreen> createState() => _RacingLightScreenState();
}

class _RacingLightScreenState extends State<RacingLightScreen> {
  // Anzahl Kreise, die bereits hell sind (0 bis 4)
  int _litCount = 0;

  // Speichert, wann alle hell waren, um Reaktionszeit zu messen.
  DateTime? _allLitTime;

  // Speicherung der letzten gemessenen Reaktionszeit (ms)
  int? _reactionTimeMs;

  // Timer-Referenz für das sukzessive Ändern der Kreisfarben
  Timer? _sequenceTimer;

  int runAmount = 1;
  int runs = 0;
  List<int> scoreList = [];
  Map<String, int> score = Map();

  @override
  void initState() {
    super.initState();

    runAmount = widget.configData["runs"] as int;

    _startSequence();
  }

  @override
  void dispose() {
    _sequenceTimer?.cancel();
    super.dispose();
  }

  /// Startet die Sequenz: Kreise nacheinander „aufhellen“, dann alle zurücksetzen
  void _startSequence() {
    // Reset
    setState(() {
      _litCount = 0;
      _allLitTime = null;
      _reactionTimeMs = null;
    });

    // Alle 800ms incrementieren wir _litCount, bis 4 erreicht ist
    int steps = 0;
    _sequenceTimer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
      setState(() {
        steps++;
        _litCount = steps;
        
      });
      if (steps >= 5) {
        // Jetzt sind alle 4 Kreise hell
        _allLitTime = DateTime.now(); // Zeitpunkt merken
        // Wir stoppen den Timer, um weitere Steps zu verhindern
        timer.cancel();
      }
    });
  }

  /// Handler für TapDown auf dem großen Kreis
  void _onCircleTapDown(TapDownDetails details) {
    // Nur wenn alle Kreise hell sind und wir noch keine Reaktionszeit gemessen haben
    if (_litCount == 5 && _allLitTime != null) {
      final now = DateTime.now();
      final diff = now.difference(_allLitTime!).inMilliseconds;
      setState(() {
        _reactionTimeMs = diff;
        
        score["reaction time run $runs" ] = _reactionTimeMs as int;
        scoreList.add(_reactionTimeMs as int);
        runs++;

        if(runs == runAmount){
          int sum = 0;
          for(var elem in scoreList)
          {
            sum += elem;
          }
          score["average reaction time ms"] = sum~/runs; // integer division otherwise it would be casted to double
          widget.callbackWhenDone(score);
        }
        else{
          _startSequence();
        }
        
      });

      // Kleines Reset der Kreise (alle wieder dunkel)
      setState(() {
        _litCount = 0;
        _allLitTime = null;
      });
    } else {
      // Optional: Wenn man nochmal tippt, ohne dass alle hell sind
      // => ignorieren oder was anderes tun
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("racing lights circles: ${_reactionTimeMs ?? 0} ")),
      backgroundColor: ReactionProConstants.backgroundColor,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Oberer Bereich mit 4 Kreisen
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                bool isLit = index < _litCount && _litCount < 5;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isLit ? ( (runs%2==0) ? ReactionProConstants.whitishTextColor : ReactionProConstants.green) : ReactionProConstants.silver,
                  ),
                );
              }),
            ),
            const SizedBox(height: 40),

            // Großer Kreis als Druckfläche
            GestureDetector(
              onTapDown: _onCircleTapDown,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ReactionProConstants.commandColor,
                  border: Border.all(
                    color: ReactionProConstants.silver, 
                    width: 4,
                  ),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Tap',
                  style: TextStyle(
                    color: ReactionProConstants.backgroundColor, 
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Anzeige der Reaktionszeit
            if (_reactionTimeMs != null) 
              Text(
                'Reaktionszeit: $_reactionTimeMs ms',
                style: const TextStyle(
                  color: ReactionProConstants.whitishTextColor,
                  fontSize: 18,
                ),
              ),
          ],
        ),
      ),
    );
  }
}