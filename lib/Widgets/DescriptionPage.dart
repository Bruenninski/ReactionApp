import 'package:flutter/material.dart';
import 'package:reaction_pro_prototype/reaction_pro_constants.dart';

class DescriptionPage extends StatelessWidget {
  final String gameName;
  final String description;
  final VoidCallback onOk;

  const DescriptionPage({
    Key? key,
    required this.gameName,
    required this.description,
    required this.onOk,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ReactionProConstants.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Reaction Pro\n$gameName',
          style: TextStyle(color: ReactionProConstants.commandColor, fontSize: 24),
        ),
        centerTitle: true,
        backgroundColor: ReactionProConstants.backgroundColor,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1) Der mittige Bereich für den Beschreibungstext
            Expanded(
              child: SingleChildScrollView(
                // Dieser ConstrainedBox-Trick sorgt dafür,
                // dass der Text bei wenig Inhalt in der Mitte "hängen" bleibt
                // und bei viel Inhalt scrollbar ist.
                child: ConstrainedBox(
                  // Wir ziehen etwas Platz für den Button ab (z.B. 100 px),
                  // damit er unten sichtbar bleibt.
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height - 100,
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        description,
                        style: const TextStyle(
                          color: ReactionProConstants.whitishTextColor,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // 2) OK-Button am unteren Rand
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ElevatedButton(
                onPressed: onOk,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ReactionProConstants.commandColor,
                  foregroundColor: ReactionProConstants.backgroundColor,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 16),
                ),
                child: const Text(
                  'OK',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
