import 'package:flutter/material.dart';
import 'pages/splash_page.dart';
import 'screens/input_screen.dart';

void main() {
  runApp(const TcpApp());
}

class TcpApp extends StatelessWidget {
  const TcpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simulación TCP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const SplashPage(),
    );
  }
}
