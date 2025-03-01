import 'package:flutter/widgets.dart';
import 'package:reaction_pro_prototype/Widgets/FallingDots.dart';
import 'package:reaction_pro_prototype/Widgets/countDown.dart';

import 'package:reaction_pro_prototype/main.dart';
import 'reaction_pro_menu_definitions.dart';

enum GameStep { settings, countdown, game, save, webrequest, done }

abstract class Gameflow extends StatefulWidget{
  // TODO: The Settings page will need a maybe string, that it can choose from a config, what is need for values list of (name, min, max) and maybe load a default and returns a dictionary with that settings
  final Widget? settings;
  final Widget? countdown;
  // todo: the game needs as input the dictionary from the settings. returns a dict with values to save and to send
  final Widget game;
  // todo: takes calues from the game and saves them in specific hive
  final Widget? save;
  // todo: takes values from the game and sends them to server
  final Widget? webrequest;
  // todo: feedback for user

  Gameflow({this.settings, this.countdown, required this.game, this.save, this.webrequest});
  @override
  _GameFlowState createState() => _GameFlowState();
}

class _GameFlowState extends State<Gameflow> {
  GameStep _currentStep = GameStep.settings;

  void nextStep(){
    setState(() {
      _currentStep = GameStep.values.elementAt((_currentStep.index+1)%GameStep.values.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> nextWidgets = List.empty(growable: true);
      nextWidgets.add(FallingDots());

    switch (_currentStep){
      case GameStep.settings:
        if (widget.settings != null){
          return widget.settings as Widget;
        }
      case GameStep.countdown:
        if(widget.countdown != null){
          return CountDown(startSeconds: 3, nextWidgets: nextWidgets); // todo put is as default, therefore rewrite, that nextWidgets is not used anymore
        }
      case GameStep.game:
        return widget.game;
      case GameStep.save:
        if(widget.save != null){
          return widget.save as Widget;
        }
      case GameStep.webrequest:
        if(widget.webrequest != null){
          return widget.webrequest as Widget;
        }  
      case GameStep.done:{
        Navigator.of(context).popUntil((route) => route.isFirst); // not sure how this return should be handled normally
        return ReactionProMenu(configList: ReactionProMenuDefinitions.reactionProMainMenuEntries,);
      }    
    }
    Navigator.of(context).popUntil((route) => route.isFirst); // not sure how this return should be handled normally
    throw UnimplementedError();
  }

}