import 'package:flutter/material.dart';
import 'package:flutter_tellus/tela/splash/splash_screen.dart';
import 'package:flutter_tellus/tela/home/home_screen.dart';
import 'package:flutter_tellus/tela/analise/analise_screen.dart';
import 'package:flutter_tellus/tela/resultado/resultado_screen.dart';
import 'package:flutter_tellus/tela/historico/historico_screen.dart';
import 'package:flutter_tellus/tela/perfil/perfil_screen.dart';
import 'package:flutter_tellus/core/modelos/analise_model.dart';
import 'package:permission_handler/permission_handler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await requestPermissions();
  runApp(const TellusApp());
}

Future<void> requestPermissions() async {
  // Permissões para Bluetooth e Localização (Android)
  if (await Permission.bluetooth.isDenied) {
    await Permission.bluetooth.request();
  }
  if (await Permission.bluetoothScan.isDenied) {
    await Permission.bluetoothScan.request();
  }
  if (await Permission.bluetoothConnect.isDenied) {
    await Permission.bluetoothConnect.request();
  }
  if (await Permission.locationWhenInUse.isDenied) {
    await Permission.locationWhenInUse.request();
  }
}

class TellusApp extends StatelessWidget {
  const TellusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tellus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B8F54)),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/home': (context) => const HomeScreen(),
        '/analise': (context) => const AnaliseScreen(),
        '/historico': (context) => const HistoricoScreen(),
        '/perfil': (context) => const PerfilScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/resultado') {
          final analise = settings.arguments as AnaliseModel;
          return MaterialPageRoute(
            builder: (context) => ResultadoScreen(analise: analise),
          );
        }
        return null;
      },
    );
  }
}