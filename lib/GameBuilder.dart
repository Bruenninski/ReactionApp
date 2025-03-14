import 'package:reaction_pro_prototype/SettingsRange.dart';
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
        return FallingDots(configData: configData, callbackWhenDone: callbackWhenDone);
      case Functionality.followNine:
        return FollowNineScreen(configData: configData, callbackWhenDone: callbackWhenDone);
      case Functionality.racingLights:
        return RacingLightScreen(configData: configData, callbackWhenDone: callbackWhenDone);
      

    default:
    return Underconstruction();
    }
    
  }

  static String gameName(Functionality game){
    switch (game)    {
        case Functionality.crossingDots:
        return "Crossing Dots";
      case Functionality.fallingDots:
        return "Falling Dots";
      case Functionality.followNine:
        return "FollowNineScreen";
      case Functionality.racingLights:
        return "RacingLightScreen";
      

    default:
    return "Underconstruction";
    }
  }

  static Map<String, SettingRange> getDefaultSettings(Functionality gameMode){
    switch(gameMode){
      case Functionality.crossingDots:
        return {
          "Dot size": SettingRange(min:5, max: 70, defaultValue: 20)
        };
      case Functionality.fallingDots:
        return {
          "average dot size": SettingRange(min: 10, max: 70, defaultValue: 30),
          "playtime in seconds": SettingRange(min: 30, max: 180, defaultValue: 120),
        };
      case Functionality.followNine:
        return {
          "playtime": SettingRange(min: 20, max: 60, defaultValue: 30),
        };
      case Functionality.racingLights:
      return {
        "runs": SettingRange(min: 1, max: 5, defaultValue: 1),
      };

      default:
        return {};
    }
  }

}