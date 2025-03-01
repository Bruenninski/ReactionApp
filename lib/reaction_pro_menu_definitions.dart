import 'package:flutter/material.dart';

enum Functionality{
  underConstruction,
  basicMenu,
  crossingDots,
  racingLights,
  followNine,
  fallingDots,
  hiveTest
}

class ReactionProMenuDefinitions {
  

  static const List<Map<String, dynamic>> reactionProMainMenuEntries = [
    {
      'icon': Icons.grid_view,
      'title': 'RACE',
      'subtitle': '03 DAYS 12 HRS 49 MINS',
      'widgetBehind': Functionality.underConstruction
    },
    {
      'icon': Icons.circle,
      'title': 'BASIC',
      'widgetBehind': Functionality.basicMenu
    },
    {
      'icon': Icons.change_history,
      'title': 'FORM',
      'widgetBehind': Functionality.underConstruction
    },
    {
      'icon': Icons.palette,
      'title': 'COLOR',
      'widgetBehind': Functionality.underConstruction
    },
    {
      'icon': Icons.star,
      'title': 'PRO',
      'widgetBehind': Functionality.underConstruction
    },
    {
      'icon': Icons.table_chart,
      'title': 'TABLE',
      'widgetBehind': Functionality.underConstruction
    },
    {
      'icon': Icons.smart_toy,
      'title': 'AI TRAINER',
      'widgetBehind': Functionality.underConstruction
    },
    {
      'icon': Icons.gamepad,
      'title': 'CONTROLLER',
      'widgetBehind': Functionality.underConstruction
    },
    
  ];

  static const List<Map<String, dynamic>> reactionProBasicMenuEntries = [
    {
      'icon': Icons.electric_bolt,
      'title': 'Racing Light',
      'widgetBehind': Functionality.racingLights
    },
    {
      'icon': Icons.animation_rounded,
      'title': 'Crossing Dots',
      'widgetBehind': Functionality.crossingDots
    },
    {
      'icon': Icons.expand_circle_down,
      'title': 'Falling Dots',
      'widgetBehind': Functionality.fallingDots
    },
    {
      'icon': Icons.apps,
      'title': 'Follow Nine',
      'widgetBehind': Functionality.followNine
    },
    {
      'icon': Icons.abc,
      'title': 'Hive Test', // Todo: remove before production
      'widgetBehind': Functionality.hiveTest
    },
  ];
}