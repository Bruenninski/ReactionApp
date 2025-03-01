import 'package:reaction_pro_prototype/Widgets/FallingDots.dart';
import 'package:reaction_pro_prototype/Widgets/FollowNine.dart';
import 'package:reaction_pro_prototype/Widgets/RacingLight.dart';
import 'package:reaction_pro_prototype/Widgets/crossingcircles.dart';
import 'package:reaction_pro_prototype/Widgets/underConstruction.dart';
import 'package:reaction_pro_prototype/reaction_pro_menu_definitions.dart';
import 'package:flutter/material.dart';

class Gamebuilder {
  Gamebuilder._();


  static Widget buildGame(Functionality game, Map<String, int> configData, void Function(Map<String,int>) callbackWhenDone ){
    switch(game){
      case Functionality.crossingDots:
        return CrossingCircles(configData: configData, callbackWhenDone: callbackWhenDone);
      case Functionality.fallingDots:
        return FallingDots();
      case Functionality.followNine:
        return FollowNineScreen();
      case Functionality.racingLights:
        return RacingLightScreen();
      

    default:
    return Underconstruction();
    }
    
  }
}