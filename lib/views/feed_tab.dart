// lib/views/feed_tab.dart
import 'package:flutter/material.dart';
import '../controllers/neo_controller.dart';
import '../models/neo_item.dart';
import 'lookup_details_page.dart';

class FeedTab extends StatefulWidget {
  final NeoController controller;
  const FeedTab({super.key, required this.controller});

  @override
  State<FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends State<FeedTab> {
  DateTime selectedDate = DateTime(2024, 1, 1);
  bool loading = false;
  String? error;
  List<NEOItem> items = [];

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(2025, 12, 31),
      helpText: 'Selecione uma data (busca 7 dias)',
    );
    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  Future<void> _fetchFeed() async {
    setState(() {
      loading = true;
      error = null;
      items = [];
    });

    try {
      final list = await widget.controller.getFeed(selectedDate);
      setState(() => items = list);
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
    return Column(
      children: [
        // Filtros simples
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Data inicial: ${_fmtDate(selectedDate)} (busca 7 dias)',
                ),
              ),
              TextButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.date_range),
                label: const Text('Escolher data'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: _fetchFeed,
                icon: const Icon(Icons.download),
                label: const Text('Buscar'),
              ),
            ],
          ),
        ),
        if (loading) const LinearProgressIndicator(),
        if (error != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Erro: $error',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        Expanded(
          child: items.isEmpty && !loading && error == null
              ? const Center(
                  child: Text('Nenhum resultado. Escolha uma data e busque.'),
                )
              : ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final it = items[i];
                    final dateStr = it.closeApproachDate != null
                        ? _fmtDate(it.closeApproachDate!)
                        : '—';
                    return ListTile(
                      title: Text('${it.name}  (${it.id})'),
                      subtitle: Text(
                        'Aproximação: $dateStr\n'
                        'Perigoso? ${it.hazardous ? 'Sim' : 'Não'} • '
                        'Vel.: ${it.velocityKmS?.toStringAsFixed(2) ?? '—'} km/s • '
                        'Dist.: ${it.missDistanceKm?.toStringAsFixed(0) ?? '—'} km',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => LookupDetailsPage(
                              controller: widget.controller,
                              asteroidId: it.id,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
