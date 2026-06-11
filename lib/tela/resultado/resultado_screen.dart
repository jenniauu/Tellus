import 'package:flutter/material.dart';
import 'package:flutter_tellus/compartilhado/widgets/bottom_nav_bar.dart';
import 'package:flutter_tellus/core/modelos/analise_model.dart';

class ResultadoScreen extends StatelessWidget {
  final AnaliseModel analise;

  const ResultadoScreen({super.key, required this.analise});

  @override
  Widget build(BuildContext context) {
    final bool isModoEspecifico = analise.tipoAnalise == 'especifica';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Image.asset('assets/imagens/tellus.png', height: 70),
            const SizedBox(width: 8),
            const Text('Tellus',
                style: TextStyle(
                    color: Color(0xFF222A44),
                    fontWeight: FontWeight.bold,
                    fontSize: 22)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Análise',
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF222A44))),
            const SizedBox(height: 8),
            Text(
              isModoEspecifico
                  ? 'Cultura: ${analise.culturaPrincipal}'
                  : 'Culturas Compatíveis',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 24),

            // Exibe ranking se for modo compatíveis, senão exibe card de fertilidade
            if (!isModoEspecifico && analise.rankingCulturas != null)
              _buildRankingList(analise.rankingCulturas!)
            else
              Center(child: _buildFertilidadeCard(analise.fertilidade)),

            const SizedBox(height: 32),

            const Text(
              'Parâmetros do Solo',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF222A44)),
            ),
            const SizedBox(height: 16),
            _buildParametrosGrid(analise.parametros),

            const SizedBox(height: 24),

            // Aviso do sensor
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber, color: Colors.orange, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Aviso: O sensor pode apresentar margens de erro.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Botão "FAZER NOVA ANÁLISE"
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF222A44),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/analise');
                },
                child: const Text('FAZER NOVA ANÁLISE',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            // Corrige navegação para Home
            Navigator.popUntil(context, (route) => route.isFirst);
            Navigator.pushReplacementNamed(context, '/home');
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, '/historico');
          } else if (index == 3) {
            Navigator.pushReplacementNamed(context, '/perfil');
          }
        },
      ),
    );
  }

  // Card de fertilidade (usado apenas no modo específico)
  Widget _buildFertilidadeCard(int fertilidade) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Fertilidade',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              height: 140,
              width: 140,
              child: CircularProgressIndicator(
                value: fertilidade / 100,
                strokeWidth: 18,
                backgroundColor: Colors.white,
                color: fertilidade >= 80
                    ? const Color(0xFF5B8F54)
                    : (fertilidade >= 50 ? Colors.amber : Colors.red),
              ),
            ),
            Column(
              children: [
                Text('$fertilidade%',
                    style: const TextStyle(
                        fontSize: 36, fontWeight: FontWeight.bold)),
                Text(
                  fertilidade >= 80
                      ? 'Alta'
                      : (fertilidade >= 50 ? 'Média' : 'Baixa'),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  // Lista de culturas compatíveis (ranking)
  Widget _buildRankingList(List<Map<String, dynamic>> ranking) {
    return Column(
      children: ranking.map((cultura) {
        final nome = cultura['nome'] as String;
        final compat = cultura['compatibilidade'] as int;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                  color: Colors.grey.withAlpha(20),
                  blurRadius: 4,
                  offset: const Offset(0, 2)),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(nome,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w600)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF5B8F54).withAlpha(51),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text('$compat%',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Color(0xFF5B8F54))),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // Grid de parâmetros (igual ao anterior)
  Widget _buildParametrosGrid(Map<String, dynamic> dados) {
    final parametros = [
      {'nome': 'Umidade', 'valor': dados['H'] ?? 0.0, 'unidade': '%'},
      {'nome': 'Temperatura', 'valor': dados['T'] ?? 0.0, 'unidade': '°C'},
      {'nome': 'pH', 'valor': dados['pH'] ?? 0.0, 'unidade': ''},
      {'nome': 'Condutividade', 'valor': dados['EC'] ?? 0, 'unidade': ' µS/cm'},
      {'nome': 'Nitrogênio', 'valor': dados['N'] ?? 0, 'unidade': ' mg/kg'},
      {'nome': 'Fósforo', 'valor': dados['P'] ?? 0, 'unidade': ' mg/kg'},
      {'nome': 'Potássio', 'valor': dados['K'] ?? 0, 'unidade': ' mg/kg'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.2),
      itemCount: parametros.length,
      itemBuilder: (context, index) {
        final p = parametros[index];
        final backgroundColor = index % 2 == 0
            ? const Color(0xFF5B8F54).withAlpha(51)
            : const Color(0xFF6F89E5).withAlpha(51);
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                  color: Colors.grey.withAlpha(20),
                  blurRadius: 4,
                  offset: const Offset(0, 2)),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(p['nome'] as String,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.grey)),
              const SizedBox(height: 6),
              Text(
                '${p['valor']}${p['unidade']}',
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF222A44)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}