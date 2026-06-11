class AnaliseModel {
  final String id;
  final DateTime data;
  final String soloNome;
  final String tipoAnalise;
  final String? culturaPrincipal;
  final List<Map<String, dynamic>>? rankingCulturas;
  final int fertilidade;
  final Map<String, dynamic> parametros;
  final List<String> recomendacoes;

  AnaliseModel({
    required this.id,
    required this.data,
    required this.soloNome,
    required this.tipoAnalise,
    this.culturaPrincipal,
    this.rankingCulturas,
    required this.fertilidade,
    required this.parametros,
    required this.recomendacoes,
  });
}

// Lista global
List<AnaliseModel> analisesSalvas = [];