import 'package:flutter/material.dart';
import 'package:reaction_pro_prototype/reaction_pro_constants.dart';

class StatsPage extends StatelessWidget {
  final Map<String, int> scores;
  final VoidCallback onDone;
  final String gameName;

  const StatsPage({
    Key? key,
    required this.scores,
    required this.onDone,
    required this.gameName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ReactionProConstants.backgroundColor, // dunkler Hintergrund
      appBar: AppBar(
        title: const Text('Reaction Pro\nStatistik',
            style: TextStyle(color: ReactionProConstants.commandColor, fontSize: 24)),
        backgroundColor: ReactionProConstants.backgroundColor,
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Oberer Titel/Überschrift
              Text(
                gameName,
                style: TextStyle(
                  color: ReactionProConstants.whitishTextColor,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 24),

              // Liste der Scores
              Expanded(
                child: ListView.builder(
                  itemCount: scores.length,
                  itemBuilder: (context, index) {
                    final entry = scores.entries.elementAt(index);
                    final label = entry.key;
                    final value = entry.value;
                    return _buildScoreItem(label, value);
                  },
                ),
              ),

              // Abgrenzung
              const SizedBox(height: 16),

              // Button am unteren Rand
              ElevatedButton(
                onPressed: onDone,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ReactionProConstants.commandColor,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 16),
                ),
                child: const Text(
                  'Back to Menu',
                  style: TextStyle(color: ReactionProConstants.backgroundColor, fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreItem(String label, int value) {
    // Beispiel: wir setzen 300ms als "max" in der Progressbar,
    // damit man etwas optisches Feedback hat. Anpassen nach Bedarf.
    const maxMs = 300.0; 
    final progress = (value / maxMs).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Zeile: "Label: 123ms"
          Text(
            '$label: ${value}',
            style: const TextStyle(color: ReactionProConstants.whitishTextColor, fontSize: 16),
          ),
          const SizedBox(height: 6),
          // Fortschrittsanzeige
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              color: ReactionProConstants.commandColor,
              backgroundColor: ReactionProConstants.whitishTextColor,
              minHeight: 10,
            ),
          ),
        ],
      ),
    );
  }
}
