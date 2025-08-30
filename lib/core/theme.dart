import 'package:flutter/material.dart';

// Gradient putih ke ungu
LinearGradient topWhiteToLavender() {
  return const LinearGradient(
    colors: [Colors.white, Color(0xFFDED5F1)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
