import 'dart:math';

import 'package:flutter/material.dart';
import 'package:reaction_pro_prototype/AbstractGameClass.dart';
import 'package:reaction_pro_prototype/reaction_pro_constants.dart';


class CrossingCircles extends Abstractgameclass{
  @override
  _CrossingCirclesState createState() => _CrossingCirclesState();

  const CrossingCircles({super.key, required super.configData, required super.callbackWhenDone});
}

class _CrossingCirclesState extends State<CrossingCircles> with SingleTickerProviderStateMixin{
  late AnimationController _controller;
  late Animation<Offset> _animation1;
  late Animation<Offset> _animation2;
  Stopwatch timer = Stopwatch();
  late CirclePainter circles;
  int elapsedMilliseconds = 0;
  int animationTime_ms = 3000;
  double distance = 0;
  Offset? middlePosition;
  double dotsize = ReactionProConstants.standardDotSize;

  @override
  void initState(){
    super.initState();

    dotsize = (widget.configData["Dot size"] as int).toDouble();

    _controller = AnimationController(vsync: this, duration: Duration(milliseconds: animationTime_ms))
        ..addStatusListener((status){
      if(AnimationStatus.completed == _controller.status){
        Map<String, int> score = Map<String, int>();
        score["test"] = 1; // todo: just a testscore, delete when real score is there
        widget.callbackWhenDone(score);
      }
      
      });
    timer = Stopwatch();
    _animation1 = Tween<Offset>(
      begin: Offset(0,0),
      end: Offset(1,1)
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));


    _animation2 = Tween<Offset>(
      begin: Offset(1, 0),
      end: Offset(0, 1)
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _controller.repeat(reverse:false, count: 3);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){

    return Scaffold(
      appBar: AppBar(
        title: Text("moving circles: ${elapsedMilliseconds} distance: ${distance}"),
      ),
      body: GestureDetector(
        onTapDown:(TapDownDetails details) => setState(() {
          elapsedMilliseconds = stopTimer();
          distance = tapDistance(details);
        
        }), 
        child: AnimatedBuilder(animation: Listenable.merge([_animation1, _animation2]), builder: (context, child) {
          return CustomPaint(
            foregroundPainter: CirclePainter(_animation1.value, _animation2.value, startTimer, dotsize),
            child: Container(
              color: ReactionProConstants.backgroundColor,
            ),
            
            );
          }
        ),
      )
      
      
      
  );
    
  }

  void startTimer(Offset position) {
    timer.reset();
    timer.start();
    middlePosition = position;
  }

  int stopTimer(){
    timer.stop();
    return timer.elapsedMilliseconds;
  }

  double tapDistance(TapDownDetails details){
    Offset off = middlePosition ?? Offset(0, 0);
    double x = (details.localPosition.dx - off.dx).abs();
    double y = (details.localPosition.dy - off.dy).abs();

    return sqrt(x*x + y*y);
  }
}



class CirclePainter extends CustomPainter {
  final Offset position1;
  final Offset position2;
  final void Function(Offset position)? onCirclesIntersect;
  final double dotsize;

  CirclePainter(this.position1, this.position2, this.onCirclesIntersect, [double? dotsize]) : dotsize = dotsize ?? ReactionProConstants.standardDotSize;

  @override
  void paint(Canvas canvas, Size size){
    final circlePosition1 = Offset(position1.dx*size.width, position1.dy*size.height);
    final circlePosition2 = Offset(position2.dx*size.width, position2.dy*size.height);

    final paint = Paint()
      ..color = ReactionProConstants.commandColor
      ..style = PaintingStyle.fill;

    canvas.drawCircle(circlePosition1, dotsize, paint);
    canvas.drawCircle(circlePosition2, dotsize, paint);
    

    if( (circlePosition2.dx - circlePosition1.dx).abs() < 0.0001){
      if (onCirclesIntersect != null){
        onCirclesIntersect!(circlePosition1);
      } 
    }
  }

  @override
  bool shouldRepaint(CirclePainter oldDelegate){
    return oldDelegate.position1.dx != position1.dx;
  }
}