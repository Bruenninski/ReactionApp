import 'package:reaction_pro_prototype/SettingsRange.dart';
import 'package:reaction_pro_prototype/Widgets/ColorGuess.dart';
import 'package:reaction_pro_prototype/Widgets/FallingDots.dart';
import 'package:reaction_pro_prototype/Widgets/FollowNine.dart';
import 'package:reaction_pro_prototype/Widgets/RacingLight.dart';
import 'package:reaction_pro_prototype/Widgets/crossingcircles.dart';
import 'Widgets/ColorTrafficLight.dart';
import 'Widgets/ColorSprint.dart';
import 'Widgets/SpeedMemory.dart';
import 'Widgets/HiddenColor.dart';

import 'Widgets/ColorReaction.dart';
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

      case Functionality.colorReaction:
        return ColorReaction(configData: configData, callbackWhenDone: callbackWhenDone);
      case Functionality.colorguess:
        return ColorGuess(configData: configData, callbackWhenDone: callbackWhenDone);
      case Functionality.trafficLight:
        return TrafficLightGame(configData: configData, callbackWhenDone: callbackWhenDone);
      case Functionality.colorSprint:
        return ColorSprintGame(configData: configData, callbackWhenDone: callbackWhenDone);
      case Functionality.speedMemory:
        return ColorMemoryGame(configData: configData, callbackWhenDone: callbackWhenDone);
      case Functionality.hiddenColor:
      return HiddenColor(configData: configData, callbackWhenDone: callbackWhenDone);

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

      case Functionality.colorReaction:
        return "Farbreaktion";
      case Functionality.colorguess:
        return "Farbtipp";
      case Functionality.colorSprint:
        return "Farbsprint";
      case Functionality.trafficLight:
        return "Ampel";
      case Functionality.speedMemory:
        return "Color Memory";
      case Functionality.hiddenColor:
        return "hidden Color";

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

      case Functionality.colorReaction:
      return{
        "runs": SettingRange(min: 1, max: 5, defaultValue: 1),
      };
      case Functionality.colorguess:
      return{
        "runs": SettingRange(min: 1, max: 5, defaultValue: 1),
      };
      case Functionality.trafficLight:
      return{
        "runs": SettingRange(min: 1, max: 5, defaultValue: 1),
      };
      case Functionality.colorSprint:
      return {
        "gametime": SettingRange(min: 15, max: 60, defaultValue: 30),
        "colorcount": SettingRange(min: 1, max: 4, defaultValue: 2),
      };
      case Functionality.speedMemory:
      return{
        "gametime": SettingRange(min: 15, max: 60, defaultValue: 30),
      };
      case Functionality.hiddenColor:
      return {
        "average color changes": SettingRange(min: 5, max: 20, defaultValue: 10),
        "variance of changes": SettingRange(min: 1, max: 5, defaultValue: 3),
      };
      default:
        return {};
    }
  }

  static String getDescription(Functionality gameMode){
    switch(gameMode){
      case Functionality.crossingDots:
        return "There are two dots. They will cross at some point in time. Tap at the point, where they meet as soon, as they meet and be as fast as possible";
      case Functionality.fallingDots:
        return "There are tons of dots, falling from the top of the screen. Try to hit them as good as possible to pop them.";
      case Functionality.followNine:
        return "There is a 3x3 field. One of the fields is filled. Tap on the filled field. Now a new field is filled. Hit the fields until the time is running out ang get as much as possible. When you hit a wrong field, the game ends early.";
      case Functionality.racingLights:
      return "The racing light will lit, one point after the other. When it turns off again, press the button as fast as possible.";

      case Functionality.colorReaction:
        return "The screen is changing color randomly. Tap as fast as possible, when the shown color is on the big circle";
      case Functionality.colorguess:
        return "An amount of different colored circles appear. Find the right one.";
      case Functionality.trafficLight:
        return "The light changes between red, yellow and green. Tap when green on the green light";
      case Functionality.colorSprint:
        return "tap circles of the shown colors as often as possible.";
      case Functionality.speedMemory:
        return "find the pairs";
      case Functionality.hiddenColor:
        return "The big circle will change its colors. Remember the first one.";
      default:
        return "You got the default text";
    }
  }

}