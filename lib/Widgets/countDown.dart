import 'package:flutter/material.dart';
import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:reaction_pro_prototype/reaction_pro_constants.dart';


class CountDown extends StatefulWidget {
  final int startSeconds;
  final List<Widget> nextWidgets;
  final String? subText;

  const CountDown({Key? key, required this.startSeconds, required this.nextWidgets, this.subText}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _CountdownState();
}

class _CountdownState extends State<CountDown> with SingleTickerProviderStateMixin{
  late int _remainingSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    Hive.openBox<String>('TestHiveBox');
    _remainingSeconds = widget.startSeconds;

    _timer = Timer.periodic(Duration(seconds: 1), (timer){
      setState(() {
        if(_remainingSeconds > 1){ // we do not show 0
          _remainingSeconds--;
        }
        else{
          // todo: call the next widget from here
          _timer?.cancel();
          Widget nextW = widget.nextWidgets.first;
          widget.nextWidgets.removeAt(0); 
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => nextW));
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      // Dunkler Hintergrund
      backgroundColor: ReactionProConstants.backgroundColor,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Haupttitel
              Text(
                'Reaction Pro',
                style: TextStyle(
                  color: ReactionProConstants.commandColor,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              
              // Untertitel
              Text(
                widget.subText ?? "", // todo: text for every widget
                style: TextStyle(
                  color:ReactionProConstants.whitishTextColor,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 40),

              // Geschichteter Kreis
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: Colors.grey, // Äußerer Ring
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: const BoxDecoration(
                      color: Colors.black, // Mittlerer Ring
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(
                          color: ReactionProConstants.commandColor, // Innerer Kreis
                          shape: BoxShape.circle,
                        ),
                        child:  Center(
                          child: Text(
                            _remainingSeconds.toString(),
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}