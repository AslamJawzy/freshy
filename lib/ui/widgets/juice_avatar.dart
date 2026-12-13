import 'package:flutter/material.dart';


class JuiceAvatar extends StatelessWidget {
  final String emoji;
  final String category;
  final double size;

  const JuiceAvatar({
    super.key,
    required this.emoji,
    required this.category,
    this.size = 56,
  });

  static Color colorFor(String category) {
    switch (category) {
      case 'Fruit':
        return Colors.orange.shade100;
      case 'Detox':
        return Colors.green.shade100;
      case 'Smoothie':
        return Colors.pink.shade100;
      default:
        return Colors.blueGrey.shade100;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colorFor(category),
        shape: BoxShape.circle,
      ),
      child: Text(emoji, style: TextStyle(fontSize: size * 0.5)),
    );
  }
}
