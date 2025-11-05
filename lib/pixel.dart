import 'package:flutter/material.dart';

class Pixel extends StatelessWidget {
  final Color color;
  final int index;
  final VoidCallback accion;

  const Pixel({
    Key? key,
    required this.color,
    required this.accion,
    required this.index,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: accion,
      child: Container(color: color),
    );
  }
}

