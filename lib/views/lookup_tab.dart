// lib/views/lookup_tab.dart
import 'package:flutter/material.dart';
import '../controllers/neo_controller.dart';
import '../models/neo_item.dart';
import 'lookup_details_page.dart';

class LookupTab extends StatefulWidget {
  final NeoController controller;
  const LookupTab({super.key, required this.controller});

  @override
  State<LookupTab> createState() => _LookupTabState();
}

class _LookupTabState extends State<LookupTab> {
  final TextEditingController idCtrl = TextEditingController(text: '3542519');
  bool loading = false;
  String? error;
  NEOItem? result;

  Future<void> _lookup() async {
    final id = idCtrl.text.trim();
    if (id.isEmpty) return;

    setState(() {
      loading = true;
      error = null;
      result = null;
    });

    try {
      final neo = await widget.controller.getById(id);
      setState(() => result = neo);
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  static String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: idCtrl,
                  decoration: const InputDecoration(
                    labelText: 'ID do asteroide (NASA JPL small body id)',
                    hintText: 'ex.: 3542519',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: _lookup,
                icon: const Icon(Icons.search),
                label: const Text('Consultar'),
              ),
            ],
          ),
          if (loading) const LinearProgressIndicator(),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text('Erro: $error', style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 12),
          if (result != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${result!.name}  (${result!.id})',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      'Aproximação mais relevante: '
                      '${result!.closeApproachDate != null ? _fmtDate(result!.closeApproachDate!) : '—'}',
                    ),
                    Text('Perigoso? ${result!.hazardous ? 'Sim' : 'Não'}'),
                    Text('Velocidade: ${result!.velocityKmS?.toStringAsFixed(2) ?? '—'} km/s'),
                    Text('Distância mínima: ${result!.missDistanceKm?.toStringAsFixed(0) ?? '—'} km'),
                    Text('Magnitude Absoluta (H): ${result!.absMagnitudeH?.toStringAsFixed(2) ?? '—'}'),
                    Text(
                        'Diâmetro estimado: ${result!.estDiameterMinM?.toStringAsFixed(1) ?? '—'}m ~ ${result!.estDiameterMaxM?.toStringAsFixed(1) ?? '—'}m'),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => LookupDetailsPage(
                              controller: widget.controller,
                              asteroidId: result!.id,
                            ),
                          ));
                        },
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('Ver detalhes'),
                      ),
                    )
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
