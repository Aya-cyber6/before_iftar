import 'package:flutter/material.dart';

class GameHint extends StatelessWidget {
  const GameHint({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          shadows: [
            Shadow(color: Colors.black, blurRadius: 5, offset: Offset(1, 1)),
          ],
        ),
      ),
    );
  }
}
