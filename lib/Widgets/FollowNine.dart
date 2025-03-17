import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:reaction_pro_prototype/AbstractGameClass.dart';
import 'package:reaction_pro_prototype/reaction_pro_constants.dart';

class FollowNineScreen extends Abstractgameclass {
  const FollowNineScreen({Key? key, required super.configData, required super.callbackWhenDone}) : super(key: key);

  @override
  State<FollowNineScreen> createState() => _FollowNineScreenState();
}

class _FollowNineScreenState extends State<FollowNineScreen> {
  // Welche Position (Index) ist gerade "aktiv"?
  // Wir nehmen eine Zahl von 0..8 für ein 3×3-Raster
  static const int SIZE = 9;
  int _activeIndex = 0;
  bool _inGame = true;
  int duration = 90;
  Timer? _timer;

  // Punkte- oder Trefferzähler
  int _score = 0;

  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    duration = widget.configData["playtime"] as int;
    _timer = Timer(Duration(seconds: duration), gameEnd);
    _activeIndex = _random.nextInt(SIZE); // irgendeiner von 0..8
  }

  void gameEnd(){
    Map<String, int> score = Map();
        score["amount"] = _score;
        widget.callbackWhenDone(score);
  }

  void _handleTap(int index) {
    setState(() {
      if(!_inGame){
        return;
      }
      if (index == _activeIndex) {
        // Richtiger Punkt => Score ++
        _score++;
        // Markiere neuen Zufalls-Punkt
        var oldIndex = _activeIndex;
        while (oldIndex == _activeIndex){
          _activeIndex = _random.nextInt(SIZE);
        }
       
      } else {
        // Falscher Punkt => Score reset
        _inGame = false;
        gameEnd();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Follow Nine Score: ${_score}' + (_inGame ? "" : " game over")),),
      backgroundColor: ReactionProConstants.backgroundColor,
      body: SafeArea(
        child: Center(
          child: AspectRatio(
            aspectRatio: 0.8, //1.6, // Breitbild-Layout; für Hochkant könnte man 0.8 wählen
            child: Container(
              color: ReactionProConstants.backgroundColor,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Linker Teil: Gitter (3x3)
                  Expanded(
                    flex: 3,
                    child: _buildGrid(),
                  ),

                  // Rechter Teil: Titel und Score
                  
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGrid() {
    // 3x3 Raster
    // Wir erstellen 9 Felder: index von 0..8
    return GridView.builder(
      itemCount: SIZE,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,  // 3 Spalten
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
      ),
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        // Bestimmen, ob dieser Kreis aktiv markiert ist:
        bool isActive = (index == _activeIndex);

        return GestureDetector(
          onTap: () => _handleTap(index),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? ReactionProConstants.commandColor : ReactionProConstants.darkGrey, // orange for active tile
              border: Border.all(
                color: ReactionProConstants.silver,
                width: 3,
              ),
            ),
          ),
        );
      },
    );
  }

}
