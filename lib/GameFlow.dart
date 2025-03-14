import 'package:flutter/widgets.dart';
import 'package:reaction_pro_prototype/GameBuilder.dart';
import 'package:reaction_pro_prototype/Widgets/DescriptionPage.dart';
import 'package:reaction_pro_prototype/Widgets/FallingDots.dart';
import 'package:reaction_pro_prototype/Widgets/SettingsPage.dart';
import 'package:reaction_pro_prototype/Widgets/StatsPage.dart';
import 'package:reaction_pro_prototype/Widgets/countDown.dart';
import 'package:reaction_pro_prototype/Widgets/underConstruction.dart';

import 'package:reaction_pro_prototype/main.dart';
import 'reaction_pro_menu_definitions.dart';

enum GameStep {description, settings, countdown, game, save, webrequest, done }

class Gameflow extends StatefulWidget{
  // TODO: The Settings page will need a maybe string, that it can choose from a config, what is need for values list of (name, min, max) and maybe load a default and returns a dictionary with that settings
  final Widget? description;
  final Widget? settings;
  final Widget? countdown;
  // todo: the game needs as input the dictionary from the settings. returns a dict with values to save and to send
  final Widget? game;
  // todo: takes calues from the game and saves them in specific hive
  final Widget? save;
  // todo: takes values from the game and sends them to server
  final Widget? webrequest;
  // todo: feedback for user
  final Functionality gameMode;

  final String? subText;

  const Gameflow({this.description, this.settings, this.countdown, this.game, this.save, this.webrequest, this.subText, required this.gameMode});
  @override
  _GameFlowState createState() => _GameFlowState();
}

class _GameFlowState extends State<Gameflow> {
  GameStep _currentStep = GameStep.description;
  Map<String, int> configuration= Map();
  Map<String, int>? score;

  void nextStep(){
    setState(() {
      incrementStep();
    });
  }

  void getScore(Map<String, int> score){
    this.score = score;
    nextStep();
  }

  void getSettings(Map<String, int> settings){
    this.configuration = settings;
    nextStep();
  }

  void incrementStep(){
    _currentStep = GameStep.values.elementAt((_currentStep.index+1)%GameStep.values.length);
  }

  @override
  Widget build(BuildContext context) {

    if(_currentStep == GameStep.description){
      return DescriptionPage(gameName: Gamebuilder.gameName(widget.gameMode), description: Gamebuilder.getDescription(widget.gameMode), onOk: nextStep);
    }
    
    if (_currentStep == GameStep.settings){
      return SettingsPage(gameName: Gamebuilder.gameName(widget.gameMode), hiveBoxName: Gamebuilder.gameName(widget.gameMode), settingMap: Gamebuilder.getDefaultSettings(widget.gameMode), settingsCallback: getSettings);
    }
    if (_currentStep == GameStep.countdown)
    {
      return CountDown(startSeconds: 3, onDone: nextStep, subText: widget.subText,); // todo put is as default, therefore rewrite, that nextWidgets is not used anymore
    }

    if (_currentStep == GameStep.game){
      return Gamebuilder.buildGame(widget.gameMode, configuration, getScore);
    }
    if(_currentStep == GameStep.save) {
      
      return StatsPage(scores: score as Map<String, int>, onDone: nextStep, gameName: Gamebuilder.gameName(widget.gameMode),);
      
      //incrementStep();
    }
    if (_currentStep == GameStep.webrequest){
      if(widget.webrequest != null){
        return widget.webrequest as Widget;
      }  
      incrementStep();
    }
    return ReactionProMenu(configList: ReactionProMenuDefinitions.reactionProMainMenuEntries, toplayer: true,);
  }      
}

