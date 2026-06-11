class AnaliseModel {
  final String id;
  final DateTime data;
  final String soloNome;
  final String tipoAnalise; // "especifica" ou "compatíveis"
  final String? culturaPrincipal;
  final List<Map<String, dynamic>>? rankingCulturas;
  final int fertilidade;
  final Map<String, dynamic> parametros;
  final List<String> recomendacoes; // 🌟 ADICIONADO: Guarda as dicas de manejo e calibração

  AnaliseModel({
    required this.id,
    required this.data,
    required this.soloNome,
    required this.tipoAnalise,
    this.culturaPrincipal,
    this.rankingCulturas,
    required this.fertilidade,
    required this.parametros,
    required this.recomendacoes, // Requerido no construtor
  });
}

// Lista global
List<AnaliseModel> analisesSalvas = [];