import 'package:flutter/material.dart';
import 'package:flutter_tellus/compartilhado/widgets/bottom_nav_bar.dart';
import 'package:flutter_tellus/tela/resultado/resultado_screen.dart';
import 'package:intl/intl.dart';
import 'package:flutter_tellus/core/modelos/analise_model.dart';
import 'package:flutter_tellus/core/constantes/app_constantes.dart';
import 'package:intl/date_symbol_data_local.dart';

class HistoricoScreen extends StatefulWidget {
  const HistoricoScreen({super.key});

  @override
  State<HistoricoScreen> createState() => _HistoricoScreenState();
}

class _HistoricoScreenState extends State<HistoricoScreen> {
  int _currentIndex = 2;
  String searchQuery = '';
  String? filtroCultura;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('pt_BR'); // Configura data em português
  }

  List<AnaliseModel> get analisesFiltradas {
    return analisesSalvas.where((analise) {
      final matchesSearch =
          analise.soloNome.toLowerCase().contains(searchQuery.toLowerCase()) ||
              (analise.culturaPrincipal
                      ?.toLowerCase()
                      .contains(searchQuery.toLowerCase()) ??
                  false);

      final matchesFilter = filtroCultura == null ||
          analise.culturaPrincipal == filtroCultura ||
          analise.tipoAnalise == 'compatíveis';

      return matchesSearch && matchesFilter;
    }).toList()
      ..sort((a, b) => b.data.compareTo(a.data)); // Mais recente primeiro
  }

  @override
  Widget build(BuildContext context) {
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
        actions: [
          IconButton(
              icon: const Icon(Icons.settings, color: Color(0xFF222A44)),
              onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          const Text('Seus Solos',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF222A44))),

          // Barra de Pesquisa + Filtro
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Buscar solo ou cultura...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onChanged: (value) => setState(() => searchQuery = value),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.filter_list, color: Color(0xFF222A44)),
                  onPressed: _showFilterDialog,
                ),
              ],
            ),
          ),

          Expanded(
            child: analisesFiltradas.isEmpty
                ? const Center(child: Text('Nenhuma análise encontrada ainda'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: analisesFiltradas.length,
                    itemBuilder: (context, index) {
                      final analise = analisesFiltradas[index];
                      return _buildAnaliseCard(analise);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/analise'),
        backgroundColor: const Color(0xFF222A44),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 0) Navigator.pushReplacementNamed(context, '/home');
          if (index == 1) Navigator.pushReplacementNamed(context, '/analise');
          if (index == 3) Navigator.pushReplacementNamed(context, '/perfil');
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
        // Procure pelo onTap dentro do ListView do seu histórico
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              // 🌟 CORREÇÃO: Alinhado com o novo construtor estruturado
              builder: (_) => ResultadoScreen(analise: analise),
            ),
          );
        },
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtrar por Cultura'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                title: const Text('Todas'),
                onTap: () {
                  setState(() => filtroCultura = null);
                  Navigator.pop(context);
                },
              ),
              ...AppConstante.culturas.map((cultura) => ListTile(
                    title: Text(cultura),
                    onTap: () {
                      setState(() => filtroCultura = cultura);
                      Navigator.pop(context);
                    },
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
