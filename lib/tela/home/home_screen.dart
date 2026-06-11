import 'package:flutter/material.dart';
import 'package:flutter_tellus/core/constantes/app_constantes.dart';
import 'package:flutter_tellus/compartilhado/widgets/bottom_nav_bar.dart';
import 'package:flutter_tellus/core/modelos/analise_model.dart';
import 'package:flutter_tellus/tela/resultado/resultado_screen.dart';
import 'package:intl/intl.dart';
import 'package:flutter_tellus/compartilhado/widgets/weather_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // === CABEÇALHO PADRÃO (igual das outras telas) ===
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
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Color(0xFF222A44)),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Configurações em breve')),
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bem vindo(a) de volta,',
                style: TextStyle(fontSize: 16, color: Colors.grey)),
            const Text('Usuário',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),

            // Widget de Clima
            const WeatherWidget(),
            const SizedBox(height: 28),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Solos Recentes',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/historico'),
                  child: const Text('Ver todos',
                      style: TextStyle(color: Color(0xFF5B8F54))),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (analisesSalvas.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Text('Nenhuma análise realizada ainda.'),
                ),
              )
            else
              Column(
                children: analisesSalvas
                    .take(3)
                    .map((analise) => _buildAnaliseCard(analise))
                    .toList(),
              ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/analise'),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),

      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          switch (index) {
            case 1:
              Navigator.pushReplacementNamed(context, '/analise');
              break;
            case 2:
              Navigator.pushReplacementNamed(context, '/historico');
              break;
            case 3:
              Navigator.pushReplacementNamed(context, '/perfil');
              break;
          }
        },
      ),
    );
  }

  Widget _buildAnaliseCard(AnaliseModel analise) {
    final String subtitle = analise.tipoAnalise == 'especifica'
        ? analise.culturaPrincipal ?? 'Cultura Específica'
        : 'Culturas Compatíveis';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: const Color(0xFF5B8F54).withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.grass, color: Color(0xFF5B8F54), size: 32),
        ),
        title: Text(analise.soloNome,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle, style: const TextStyle(color: Color(0xFF222A44))),
            Text(DateFormat('dd/MM/yyyy HH:mm', 'pt_BR').format(analise.data),
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${analise.fertilidade}%',
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5B8F54))),
            const Text('Fert.', style: TextStyle(fontSize: 12)),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              // 🌟 CORREÇÃO: Passa o objeto completo 'analise' para a tela de resultados
              builder: (_) => ResultadoScreen(analise: analise),
            ),
          );
        },
      ),
    );
  }
}
