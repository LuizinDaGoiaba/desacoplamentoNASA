// lib/views/lookup_details_page.dart
import 'package:flutter/material.dart';
import '../controllers/neo_controller.dart';
import '../models/neo_item.dart';

class LookupDetailsPage extends StatefulWidget {
  final NeoController controller;
  final String asteroidId;
  const LookupDetailsPage({super.key, required this.controller, required this.asteroidId});

  @override
  State<LookupDetailsPage> createState() => _LookupDetailsPageState();
}

class _LookupDetailsPageState extends State<LookupDetailsPage> {
  bool loading = true;
  String? error;
  NEOItem? item;

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
      item = null;
    });

    try {
      final neo = await widget.controller.getById(widget.asteroidId);
      setState(() => item = neo);
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  static String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text('Detalhes ${widget.asteroidId}')),
      body: loading
          ? const LinearProgressIndicator()
          : error != null
              ? Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text('Erro: $error', style: const TextStyle(color: Colors.red)),
                )
              : item == null
                  ? const Center(child: Text('Sem dados.'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${item!.name} (${item!.id})', style: t.titleLarge),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              _chip('Perigoso', item!.hazardous ? 'Sim' : 'Não'),
                              _chip(
                                'Aproximação',
                                item!.closeApproachDate != null ? _fmtDate(item!.closeApproachDate!) : '—',
                              ),
                              _chip('Vel. (km/s)', item!.velocityKmS?.toStringAsFixed(2) ?? '—'),
                              _chip('Dist. (km)', item!.missDistanceKm?.toStringAsFixed(0) ?? '—'),
                              _chip('Mag. Abs (H)', item!.absMagnitudeH?.toStringAsFixed(2) ?? '—'),
                              _chip('Diâm. min (m)', item!.estDiameterMinM?.toStringAsFixed(1) ?? '—'),
                              _chip('Diâm. máx (m)', item!.estDiameterMaxM?.toStringAsFixed(1) ?? '—'),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text('Observação: valores aproximados; consulte a documentação da NASA para detalhes.'),
                        ],
                      ),
                    ),
    );
  }

  Widget _chip(String label, String value) {
    return Chip(label: Text('$label: $value'));
  }
}
