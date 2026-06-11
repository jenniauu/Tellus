import 'package:flutter/material.dart';
import 'package:flutter_tellus/compartilhado/widgets/bottom_nav_bar.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  int _currentIndex = 3;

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
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Configurações avançadas em breve')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // Foto de Perfil
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Alterar foto em breve')),
                );
              },
              child: CircleAvatar(
                radius: 60,
                backgroundColor: const Color(0xFF5B8F54).withValues(alpha: 0.2),
                child: const Icon(Icons.person,
                    size: 70, color: Color(0xFF5B8F54)),
              ),
            ),
            const SizedBox(height: 12),
            const Text('João Silva',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text('Agricultor • São Paulo',
                style: TextStyle(fontSize: 16, color: Colors.grey)),

            const SizedBox(height: 40),

            // Seções
            _buildSectionCard(
              icon: Icons.analytics,
              title: 'Minhas Análises',
              // Substitua a variável por um texto estático temporário
              subtitle: 'Visualizar análises realizadas',
              onTap: () =>
                  Navigator.pushReplacementNamed(context, '/historico'),
            ),

            _buildSectionCard(
              icon: Icons.notifications,
              title: 'Notificações',
              subtitle: 'Alertas de solo e cultivos',
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Notificações em desenvolvimento')),
              ),
            ),

            _buildSectionCard(
              icon: Icons.settings,
              title: 'Configurações',
              subtitle: 'Preferências do app',
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Configurações em breve')),
              ),
            ),

            const SizedBox(height: 40),

            // Logout
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Sair da Conta',
                    style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Colors.red),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Logout realizado')),
                  );
                  Navigator.pushReplacementNamed(context, '/splash');
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/home');
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/analise');
              break;
            case 2:
              Navigator.pushReplacementNamed(context, '/historico');
              break;
          }
        },
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFF5B8F54).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFF5B8F54), size: 28),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
