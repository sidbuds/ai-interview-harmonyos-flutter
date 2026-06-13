import 'package:flutter/material.dart';
import 'package:ai_interview_assistant/utils/score_utils.dart';

class ScoreCard extends StatelessWidget {
  final String label;
  final int score;

  const ScoreCard({
    super.key,
    required this.label,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$score',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: ScoreUtils.getScoreColor(score),
          ),
        ),
      ],
    );
  }
}
