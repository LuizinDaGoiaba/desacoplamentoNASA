// lib/main.dart
import 'package:flutter/material.dart';
import 'core/http_client.dart';
import 'services/nasa_service.dart';
import 'controllers/neo_controller.dart';
import 'views/home_page.dart';

void main() {
  // Inicializa as dependências e injeta no app
  final httpClient = HttpClient();
  final nasaService = NasaService(httpClient);
  final controller = NeoController(nasaService);

  runApp(MyApp(controller: controller));
}

class MyApp extends StatelessWidget {
  final NeoController controller;
  const MyApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NASA NeoWs MVC',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: HomePage(controller: controller),
    );
  }
}
