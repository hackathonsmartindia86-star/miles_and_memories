import 'package:flutter/material.dart';

class KeralaColors {
  // Primary Kerala Green Palette
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color coconutGreen = Color(0xFF388E3C);
  static const Color palmGreen = Color(0xFF43A047);
  static const Color backwaterGreen = Color(0xFF4CAF50);
  
  // Traditional Kerala Colors
  static const Color templeGold = Color(0xFFFFB300);
  static const Color kathakaliRed = Color(0xFFD32F2F);
  static const Color monsoonBlue = Color(0xFF1976D2);
  static const Color spiceOrange = Color(0xFFFF5722);
  
  // Natural Kerala Tones
  static const Color coconutWhite = Color(0xFFFAFAFA);
  static const Color teakBrown = Color(0xFF5D4037);
  static const Color lateriteRed = Color(0xFF8D6E63);
  static const Color backwaterBlue = Color(0xFF0277BD);
  
  // Gradients
  static const LinearGradient keralaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryGreen, coconutGreen, palmGreen],
  );
  
  static const LinearGradient sunsetGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [templeGold, spiceOrange, kathakaliRed],
  );
  
  static const LinearGradient backwaterGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backwaterBlue, monsoonBlue],
  );
}
