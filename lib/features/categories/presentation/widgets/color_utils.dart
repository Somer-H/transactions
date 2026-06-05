import 'package:flutter/material.dart';

Color parseColor(String hex) {
  try {
    final code = hex.replaceAll('#', '');
    return Color(int.parse('FF$code', radix: 16));
  } catch (_) {
    return Colors.grey;
  }
}
