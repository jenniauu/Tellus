class SoilAnalysisEngine {
  // Matriz de referência (faixas ideais por cultura)
  static final Map<String, Map<String, List<double>>> _matrizIdeal = {
    'Tomate': {
      'N': [40, 80], 'P': [40, 80], 'K': [150, 300], 'pH': [6.0, 6.5], 'EC': [960, 1600]
    },
    'Cebola': {
      'N': [20, 40], 'P': [25, 50], 'K': [100, 180], 'pH': [6.0, 6.5], 'EC': [500, 770]
    },
    'Milho': {
      'N': [25, 50], 'P': [15, 30], 'K': [80, 150], 'pH': [5.8, 6.8], 'EC': [640, 1100]
    },
    'Soja': {
      'N': [15, 30], 'P': [15, 40], 'K': [80, 120], 'pH': [5.5, 6.5], 'EC': [640, 1280]
    },
    'Batata': {
      'N': [30, 60], 'P': [30, 60], 'K': [120, 200], 'pH': [5.5, 6.5], 'EC': [550, 1100]
    },
  };

  /// Retorna a data/hora atual no fuso de Brasília (UTC-3)
  static DateTime obterDataHoraBrasilia() {
    return DateTime.now().toUtc().add(const Duration(hours: -3));
  }

  /// Calcula compatibilidade e recomendações para uma cultura específica
  static Map<String, dynamic> analisarCultura(Map<String, dynamic> dados, String cultura) {
    final requisitos = _matrizIdeal[cultura];
    if (requisitos == null) {
      return {
        'compatibilidade': 0,
        'recomendacoes': ['Cultura não encontrada na base de dados.']
      };
    }

    final n = _toDouble(dados['N']);
    final p = _toDouble(dados['P']);
    final k = _toDouble(dados['K']);
    final ph = _toDouble(dados['pH']);
    final ec = _toDouble(dados['EC']); // Condutividade elétrica

    int pontos = 0;
    final recomendacoes = <String>[];

    // Nitrogênio
    if (n >= requisitos['N']![0] && n <= requisitos['N']![1]) {
      pontos += 20;
    } else if (n < requisitos['N']![0]) {
      recomendacoes.add('• Nitrogênio (N) baixo: aplique ureia ou esterco curtido.');
    } else {
      recomendacoes.add('• Nitrogênio (N) excessivo: evite adubação nitrogenada por 30 dias.');
    }

    // Fósforo
    if (p >= requisitos['P']![0] && p <= requisitos['P']![1]) {
      pontos += 20;
    } else if (p < requisitos['P']![0]) {
      recomendacoes.add('• Fósforo (P) baixo: incorpore superfosfato simples ou farinha de ossos.');
    } else {
      recomendacoes.add('• Fósforo (P) alto: não adicionar fosfatados nesta safra.');
    }

    // Potássio
    if (k >= requisitos['K']![0] && k <= requisitos['K']![1]) {
      pontos += 20;
    } else if (k < requisitos['K']![0]) {
      recomendacoes.add('• Potássio (K) baixo: aplique cloreto de potássio ou cinzas vegetais.');
    } else {
      recomendacoes.add('• Potássio (K) alto: reduza adubação potássica, monitore salinidade.');
    }

    // pH
    if (ph >= requisitos['pH']![0] && ph <= requisitos['pH']![1]) {
      pontos += 20;
    } else if (ph < requisitos['pH']![0]) {
      recomendacoes.add('• pH ácido: realize calagem com calcário dolomítico (30 dias antes do plantio).');
    } else {
      recomendacoes.add('• pH alcalino: aplique enxofre elementar ou matéria orgânica ácida.');
    }

    // Salinidade (EC)
    if (ec >= requisitos['EC']![0] && ec <= requisitos['EC']![1]) {
      pontos += 20;
    } else if (ec < requisitos['EC']![0]) {
      recomendacoes.add('• Condutividade baixa: fertilize com sais balanceados (NPK).');
    } else {
      recomendacoes.add('• Salinidade alta: lixivie o solo com irrigação pesada e use gesso agrícola.');
    }

    // Se fertilidade geral for média/baixa (≤80), adiciona recomendações gerais
    if (pontos <= 80) {
      recomendacoes.insert(0, '⚠️ Fertilidade geral $pontos% – abaixo do ideal para $cultura.');
      recomendacoes.add('• Realize análise de solo detalhada a cada 6 meses.');
      recomendacoes.add('• Adote rotação de culturas e plantio direto para melhorar a saúde do solo.');
    } else {
      recomendacoes.insert(0, '✅ Solo adequado para $cultura! Mantenha as boas práticas.');
    }

    return {
      'compatibilidade': pontos,
      'recomendacoes': recomendacoes,
    };
  }

  /// Gera ranking de culturas compatíveis (ordem decrescente)
  static List<Map<String, dynamic>> gerarRanking(Map<String, dynamic> dados) {
    final ranking = <Map<String, dynamic>>[];

    for (var cultura in _matrizIdeal.keys) {
      final resultado = analisarCultura(dados, cultura);
      ranking.add({
        'nome': cultura,
        'compatibilidade': resultado['compatibilidade'],
        'recomendacoes': resultado['recomendacoes'],
      });
    }

    ranking.sort((a, b) => (b['compatibilidade'] as int).compareTo(a['compatibilidade'] as int));
    return ranking;
  }

  /// Converte valor para double tratando null
  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }
}