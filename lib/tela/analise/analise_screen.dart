import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_tellus/core/constantes/app_constantes.dart';
import 'package:flutter_tellus/compartilhado/widgets/bottom_nav_bar.dart';
import 'package:flutter_tellus/tela/resultado/resultado_screen.dart';
import 'package:flutter_tellus/utilidades/bluetooth.dart';
import 'package:flutter_tellus/core/modelos/analise_model.dart';
import 'package:flutter_tellus/core/servicos/soil_analysis_engine.dart';
import 'package:intl/intl.dart';

class AnaliseScreen extends StatefulWidget {
  const AnaliseScreen({super.key});

  @override
  State<AnaliseScreen> createState() => _AnaliseScreenState();
}

class _AnaliseScreenState extends State<AnaliseScreen> {
  int _currentIndex = 1;

  String? nomeNovoSolo;
  String? soloSelecionado;
  String? tipoCultivo = 'especifica';
  String? culturaEspecifica;
  String? tipoAnalise = 'pontual';
  String? frequencia;

  // Dados vindos do sensor (Bluetooth ou manual)
  Map<String, dynamic>? sensorData;
  bool isConnecting = false;
  bool isConnected = false;

  final BluetoothService bluetooth = BluetoothService();
  StreamSubscription? _bleStreamSubscription;

  final List<String> culturas = AppConstante.culturas;

  // Controladores para o formulário manual
  final TextEditingController _nController = TextEditingController();
  final TextEditingController _pController = TextEditingController();
  final TextEditingController _kController = TextEditingController();
  final TextEditingController _phController = TextEditingController();
  final TextEditingController _tempController = TextEditingController();
  final TextEditingController _umidadeController = TextEditingController();
  final TextEditingController _ecController = TextEditingController();

  @override
  void dispose() {
    _bleStreamSubscription?.cancel();
    bluetooth.disconnect();
    _nController.dispose();
    _pController.dispose();
    _kController.dispose();
    _phController.dispose();
    _tempController.dispose();
    _umidadeController.dispose();
    _ecController.dispose();
    super.dispose();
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text('Nova Análise',
                  style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF222A44))),
            ),
            const SizedBox(height: 20),

            // === DUAS OPÇÕES DE ENTRADA DE DADOS ===
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Botão Bluetooth (azul)
                Column(
                  children: [
                    FloatingActionButton(
                      heroTag: 'btn_bluetooth',
                      onPressed: isConnecting ? null : _conectarBluetooth,
                      backgroundColor: Colors.blue,
                      child: Icon(isConnected
                          ? Icons.bluetooth_connected
                          : Icons.bluetooth),
                    ),
                    const SizedBox(height: 8),
                    const Text('Bluetooth', style: TextStyle(fontSize: 12)),
                  ],
                ),
                // Opção Manual (laranja)
                Column(
                  children: [
                    FloatingActionButton(
                      heroTag: 'btn_manual',
                      onPressed: _abrirDialogManual,
                      backgroundColor: Colors.orange,
                      child: const Icon(Icons.edit),
                    ),
                    const SizedBox(height: 8),
                    const Text('Manualmente', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 25),

            // Botões Novo Solo e Solo Antigo
            Row(
              children: [
                _buildOptionButton(
                    'Novo Solo', Icons.add_circle, () => _showNovoSoloModal()),
                const SizedBox(width: 12),
                _buildOptionButton(
                    'Solo Antigo', Icons.history, () => _showSoloAntigoModal()),
              ],
            ),
            const SizedBox(height: 32),

            // Cultivo
            const Text('Cultivo',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF222A44))),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    child: _buildCultivoOption(
                        'Culturas Compatíveis',
                        tipoCultivo == 'compatíveis',
                        () => setState(() => tipoCultivo = 'compatíveis'))),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildCultivoOption(
                        'Cultura Específica',
                        tipoCultivo == 'especifica',
                        () => setState(() => tipoCultivo = 'especifica'))),
              ],
            ),

            if (tipoCultivo == 'especifica') ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: culturaEspecifica,
                hint: const Text('Escolher'),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF5B8F54).withAlpha(51),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                items: culturas
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) => setState(() => culturaEspecifica = val),
              ),
            ],
            const SizedBox(height: 32),

            // Tipo de Análise
            const Text('Tipo de Análise',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF222A44))),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    child: _buildCultivoOption(
                        'Pontual',
                        tipoAnalise == 'pontual',
                        () => setState(() => tipoAnalise = 'pontual'))),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildCultivoOption(
                        'Recorrente',
                        tipoAnalise == 'recorrente',
                        () => setState(() => tipoAnalise = 'recorrente'))),
              ],
            ),

            if (tipoAnalise == 'recorrente') ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: frequencia,
                hint: const Text('Frequência'),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF5B8F54).withAlpha(51),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                items: const [
                  DropdownMenuItem(value: 'semanal', child: Text('Semanal')),
                  DropdownMenuItem(value: 'mensal', child: Text('Mensal')),
                  DropdownMenuItem(value: 'anual', child: Text('Anual')),
                ],
                onChanged: (val) => setState(() => frequencia = val),
              ),
            ],

            const SizedBox(height: 50),

            // Botão Analisar
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF222A44),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _analisarSolo,
                child: const Text('ANALISAR',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 0) Navigator.pushReplacementNamed(context, '/home');
          if (index == 2) Navigator.pushReplacementNamed(context, '/historico');
          if (index == 3) Navigator.pushReplacementNamed(context, '/perfil');
        },
      ),
    );
  }

  // ====================== BLUETOOTH COM NOTIFICAÇÕES ======================
  Future<void> _conectarBluetooth() async {
    if (!mounted) return;
    setState(() => isConnecting = true);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('🔍 Procurando ESP32 via Bluetooth...')),
    );

    try {
      await bluetooth.scanAndConnect();
      if (!mounted) return;
      setState(() => isConnected = true);

      // 🔥 Escuta as notificações do ESP32 (dados chegam a cada 3s)
      _bleStreamSubscription = bluetooth.listenToSensorData().listen((dados) {
        if (mounted) {
          setState(() {
            sensorData = dados;
          });
          debugPrint('📊 Dados recebidos via notify: $dados');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('📊 N=${dados['N']} mg/kg, pH=${dados['pH']}')),
          );
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Aguardando dados do sensor...')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Bluetooth: $e'), backgroundColor: Colors.red),
      );
      setState(() => isConnected = false);
    } finally {
      if (mounted) setState(() => isConnecting = false);
    }
  }

  // ====================== MANUAL ======================
  void _abrirDialogManual() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Inserir dados manualmente'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildManualField('Nitrogênio (N) mg/kg', _nController),
              _buildManualField('Fósforo (P) mg/kg', _pController),
              _buildManualField('Potássio (K) mg/kg', _kController),
              _buildManualField('pH', _phController),
              _buildManualField('Temperatura (°C)', _tempController),
              _buildManualField('Umidade (%)', _umidadeController),
              _buildManualField('Condutividade (EC µS/cm)', _ecController),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              try {
                final dados = {
                  'N': double.parse(_nController.text),
                  'P': double.parse(_pController.text),
                  'K': double.parse(_kController.text),
                  'pH': double.parse(_phController.text),
                  'T': double.parse(_tempController.text),
                  'H': double.parse(_umidadeController.text),
                  'EC': double.parse(_ecController.text),
                };
                Navigator.pop(context);
                setState(() {
                  sensorData = dados;
                  isConnected = true;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('✅ Dados manuais inseridos!')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text('Preencha todos os campos com números válidos')),
                );
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  Widget _buildManualField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  // ====================== ANALISAR ======================
  void _analisarSolo() {
    if (tipoCultivo == 'especifica' && culturaEspecifica == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selecione uma cultura específica')));
      return;
    }

    if (sensorData == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Selecione Bluetooth ou insira dados manualmente')));
      return;
    }

    final dadosDoSolo = sensorData!;

    List<Map<String, dynamic>>? rankingCalculado;
    int fertilidadeGeral = 0;
    List<String> recomendacoesManejo = [];

    if (tipoCultivo == 'especifica') {
      final resultado =
          SoilAnalysisEngine.analisarCultura(dadosDoSolo, culturaEspecifica!);
      fertilidadeGeral = resultado['compatibilidade'];
      recomendacoesManejo = List<String>.from(resultado['recomendacoes']);
    } else {
      rankingCalculado = SoilAnalysisEngine.gerarRanking(dadosDoSolo);
      // Para culturas compatíveis: recomendacoes vazias, fertilidade = melhor compatibilidade
      recomendacoesManejo = [];
      fertilidadeGeral = rankingCalculado.first['compatibilidade'];
    }

    String soloNome;
    if (soloSelecionado != null && soloSelecionado!.isNotEmpty) {
      // Solo antigo selecionado: verifica se já existe um com esse nome e adiciona versão
      int versao = 1;
      String baseNome = soloSelecionado!;
      soloNome = baseNome;
      while (analisesSalvas.any((a) => a.soloNome == soloNome)) {
        versao++;
        soloNome = '$baseNome (v$versao)';
      }
    } else if (nomeNovoSolo != null && nomeNovoSolo!.isNotEmpty) {
      soloNome = nomeNovoSolo!;
    } else {
      // Fallback (caso nenhum tenha sido cadastrado)
      soloNome = tipoCultivo == 'especifica'
          ? "Solo - $culturaEspecifica"
          : "Solo - Análise Compatível";
    }

    final novaAnalise = AnaliseModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      data: SoilAnalysisEngine.obterDataHoraBrasilia(),
      soloNome: soloNome,
      tipoAnalise: tipoCultivo!,
      culturaPrincipal: culturaEspecifica,
      rankingCulturas: rankingCalculado,
      fertilidade: fertilidadeGeral,
      parametros: dadosDoSolo,
      recomendacoes: recomendacoesManejo,
    );

    analisesSalvas.insert(0, novaAnalise);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResultadoScreen(analise: novaAnalise),
      ),
    );
  }

  // ====================== WIDGETS AUXILIARES ======================
  Widget _buildOptionButton(String title, IconData icon, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.grey.withAlpha(25), blurRadius: 10)
            ],
          ),
          child: Column(
            children: [
              Icon(icon, size: 32, color: const Color(0xFF5B8F54)),
              const SizedBox(height: 8),
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, color: Color(0xFF222A44))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCultivoOption(String title, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:
              selected ? const Color(0xFF5B8F54).withAlpha(51) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: selected ? const Color(0xFF5B8F54) : Colors.grey.shade300),
        ),
        child: Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      ),
    );
  }

  void _showNovoSoloModal() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Novo Solo'),
        content: TextField(
          decoration: const InputDecoration(labelText: 'Nome do Solo'),
          onChanged: (val) => nomeNovoSolo = val,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              if (nomeNovoSolo != null && nomeNovoSolo!.isNotEmpty) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Solo "$nomeNovoSolo" cadastrado!')),
                );
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  void _showSoloAntigoModal() {
    if (analisesSalvas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nenhum solo cadastrado ainda')));
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Selecionar Solo Antigo'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            itemCount: analisesSalvas.length,
            itemBuilder: (context, index) {
              final solo = analisesSalvas[index];
              return ListTile(
                title: Text(solo.soloNome),
                subtitle: Text(DateFormat('dd/MM/yyyy').format(solo.data)),
                onTap: () {
                  setState(() => soloSelecionado = solo.soloNome);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Solo selecionado: ${solo.soloNome}')),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
