import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF5B8F54);
  static const Color darkText = Color(0xFF222A44);
  static const Color background = Color(0xFFF5F5F5);
}

class AppConstante {
  static const List<String> culturas = [
    'Tomate', 'Cebola', 'Milho', 'Soja', 'Batata'
  ];

  // Dados ideais por cultura (baseado nos PDFs)
  static final Map<String, Map<String, dynamic>> ideaisPorCultura = {
    'Tomate': {'N': [40, 80], 'P': [40, 80], 'K': [150, 300], 'pH': [6.0, 6.5], 'salinidade': [960, 1600]},
    'Cebola': {'N': [20, 40], 'P': [25, 50], 'K': [100, 180], 'pH': [6.0, 6.5], 'salinidade': [500, 770]},
    'Milho':  {'N': [25, 50], 'P': [15, 30], 'K': [80, 150],  'pH': [5.8, 6.8], 'salinidade': [640, 1100]},
    'Soja':   {'N': [15, 30], 'P': [15, 40], 'K': [80, 120],  'pH': [5.5, 6.5], 'salinidade': [640, 1280]},
    'Batata': {'N': [30, 60], 'P': [30, 60], 'K': [120, 200], 'pH': [5.5, 6.0], 'salinidade': [500, 1100]},
  };
}