// lib/views/browse_tab.dart
import 'package:flutter/material.dart';
import '../controllers/neo_controller.dart';
import '../services/nasa_service.dart';
import '../models/neo_item.dart';
import 'lookup_details_page.dart';

class BrowseTab extends StatefulWidget {
  final NeoController controller;
  const BrowseTab({super.key, required this.controller});

  @override
  State<BrowseTab> createState() => _BrowseTabState();
}

class _BrowseTabState extends State<BrowseTab> {
  bool loading = false;
  String? error;
  int page = 0;
  final int size = 20;

  List<NEOItem> items = [];
  int? totalPages;

  Future<void> _fetchBrowse({int? goTo}) async {
    final targetPage = goTo ?? page;

    setState(() {
      loading = true;
      error = null;
      if (goTo != null) items = [];
    });

    try {
      final res = await widget.controller.getBrowse(targetPage, size);
      setState(() {
        page = targetPage;
        items = res.items;
        totalPages = res.totalPages;
      });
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
    _fetchBrowse(goTo: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (loading) const LinearProgressIndicator(),
        if (error != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text('Erro: $error', style: const TextStyle(color: Colors.red)),
          ),
        Expanded(
          child: ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final it = items[i];
              final dateStr = it.closeApproachDate != null ? _fmtDate(it.closeApproachDate!) : '—';
              return ListTile(
                title: Text('${it.name}  (${it.id})'),
                subtitle: Text('Aprox.: $dateStr • Perigoso? ${it.hazardous ? 'Sim' : 'Não'}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => LookupDetailsPage(controller: widget.controller, asteroidId: it.id),
                  ));
                },
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                onPressed: page > 0 && !loading ? () => _fetchBrowse(goTo: page - 1) : null,
                icon: const Icon(Icons.chevron_left),
                label: const Text('Anterior'),
              ),
              Text('Página ${page + 1}${totalPages != null ? ' / $totalPages' : ''}'),
              OutlinedButton.icon(
                onPressed: (totalPages == null || page + 1 < (totalPages ?? double.infinity)) && !loading
                    ? () => _fetchBrowse(goTo: page + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
                label: const Text('Próxima'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
