import 'package:flutter/material.dart';

abstract class Abstractgameclass extends StatefulWidget{
  final Map<String, int> configData;
  final void Function(Map<String,int>) callbackWhenDone;

  const Abstractgameclass({
    Key? key,
    required this.configData,
    required this.callbackWhenDone,
  }) : super(key: key);
}