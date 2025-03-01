import 'package:flutter/material.dart';
import 'dart:io';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;
import 'package:reaction_pro_prototype/Widgets/FallingDots.dart';
import 'package:reaction_pro_prototype/Widgets/FollowNine.dart';
import 'package:reaction_pro_prototype/Widgets/countDown.dart';
import 'package:reaction_pro_prototype/Widgets/hiveTestWidget.dart';
import 'package:reaction_pro_prototype/Widgets/underConstruction.dart';
import 'Widgets/crossingcircles.dart';
import 'Widgets/RacingLight.dart';
import 'reaction_pro_constants.dart';
import 'reaction_pro_menu_definitions.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isAndroid || Platform.isIOS) {
    await Hive.initFlutter();
  } else {
    final dir = await getApplicationSupportDirectory();
    Hive.init(dir.path);
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: ReactionProConstants.backgroundColor),
        useMaterial3: true,
      ),
      home: ReactionProMenu(configList: ReactionProMenuDefinitions.reactionProMainMenuEntries,),//const ReactionProMainPage(),
    );
  }
}



/// A adjustable Menu class. You have to provide a List\<Map\<String, dynamic\>\> as in reaction_pro_menu_definitions. 
/// The entries of the map are formed into the menu points.
class ReactionProMenu extends StatelessWidget {
  final List<Map<String, dynamic>> configList;
  
  const ReactionProMenu({super.key, required this.configList});
  

  @override
  Widget build(BuildContext context) {
    List<Widget> menuEntries = [];
    _addHeaderToParam(menuEntries);

    for (var entry in configList) {
      menuEntries.add(buildMenuItem(context: context, 
                                    icon: entry['icon'] as IconData, 
                                    title: entry['title'] as String, 
                                    widgetBehind: entry['widgetBehind'] as Functionality , 
                                    subtitle: entry['subtitle'] as String?));
    }
    
    return Scaffold(
      appBar: AppBar(title: Text(
                  'Reaction Pro',
                  style: TextStyle(
                    color: ReactionProConstants.commandColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ), 
                iconTheme: IconThemeData(color: ReactionProConstants.commandColor,),
                centerTitle: true,
                backgroundColor: ReactionProConstants.backgroundColor,
              ),
      backgroundColor: ReactionProConstants.backgroundColor, // Hintergrundfarbe
      body: Center(
        child: Container(
          //width: 250,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ReactionProConstants.backgroundColor, // Hintergrund des Menüs
            borderRadius: BorderRadius.circular(16),
          ),
            child: SingleChildScrollView(
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: menuEntries,
            ),
          ),
        ),
      ),
    );
  }

  void _addHeaderToParam(List<Widget> widgetList){
    widgetList.add(Text(
                'MENÜ',
                style: TextStyle(
                  color: ReactionProConstants.whitishTextColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),);
    widgetList.add(SizedBox(height: 16),);
  }

  Widget buildMenuItem({required BuildContext context, required IconData icon, required String title, required Functionality widgetBehind, String? subtitle}) {
    return GestureDetector(
      onTap: () => widgetChooser(context, widgetBehind),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: ReactionProConstants.listItemBackGroundColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
              SizedBox(width: 16),
              Icon(icon, color: Colors.orange, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// This method chooses the called Widget depending on the enum it gets as parameter. It pushes the widget onto the Navigator stack, so you can go back if you want
void widgetChooser(BuildContext context, Functionality enumVal) {

  switch (enumVal){
    case Functionality.underConstruction:
      Navigator.push(context, MaterialPageRoute(builder: (context) => Underconstruction()),);
      break;
    case Functionality.basicMenu:
      Navigator.push(context, MaterialPageRoute(builder: (context) => ReactionProMenu(configList: ReactionProMenuDefinitions.reactionProBasicMenuEntries)));
      break;
    case Functionality.crossingDots:
      List<Widget> nextWidgets = List.empty(growable: true);
      nextWidgets.add(CrossingCircles());
      Navigator.push(context, MaterialPageRoute(builder: (context) => CountDown(startSeconds: 5, nextWidgets:  nextWidgets, subText: "Crossing Dots")),);
      break;
    case Functionality.racingLights:
      List<Widget> nextWidgets = List.empty(growable: true);
      nextWidgets.add(RacingLightScreen());
      Navigator.push(context, MaterialPageRoute(builder: (context) => CountDown(startSeconds: 3, nextWidgets:  nextWidgets, subText: "Racing Lights")),);
      break;
    case Functionality.followNine:
      List<Widget> nextWidgets = List.empty(growable: true);
      nextWidgets.add(FollowNineScreen());
      Navigator.push(context, MaterialPageRoute(builder: (context) => CountDown(startSeconds: 3, nextWidgets:  nextWidgets, subText: "Follow Nine")),);
      break;
    case Functionality.fallingDots:
      List<Widget> nextWidgets = List.empty(growable: true);
      nextWidgets.add(FallingDots());
      Navigator.push(context, MaterialPageRoute(builder: (context) => CountDown(startSeconds: 3, nextWidgets:  nextWidgets, subText: "Falling Dots")),);
      break;
    case Functionality.hiveTest:
      List<Widget> nextWidgets = List.empty(growable: true);
      nextWidgets.add(Hivetestwidget());
      Navigator.push(context, MaterialPageRoute(builder: (context) => CountDown(startSeconds: 1, nextWidgets:  nextWidgets, subText: "Hive test")),);
  }
}