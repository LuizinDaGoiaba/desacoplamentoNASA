// lib/services/nasa_service.dart
import '../core/constants.dart';
import '../core/http_client.dart';
import '../models/neo_item.dart';

class BrowseResponse {
  final List<NEOItem> items;
  final int? totalPages;
  BrowseResponse({required this.items, this.totalPages});
}

class NasaService {
  final HttpClient client;
  NasaService(this.client);

  Future<List<NEOItem>> fetchFeed(DateTime start, DateTime end) async {
    final uri = Uri.parse(
        '$kBaseUrl/feed?start_date=${_fmtDate(start)}&end_date=${_fmtDate(end)}&api_key=$kNasaApiKey');
    final data = await client.getJson(uri);
    final neo = data['near_earth_objects'] as Map<String, dynamic>? ?? {};
    final list = <NEOItem>[];

    for (final entry in neo.entries) {
      final dateStr = entry.key;
      final arr = (entry.value as List<dynamic>?) ?? [];
      for (final raw in arr) {
        final m = raw as Map<String, dynamic>;
        list.add(NEOItem.fromMap(m, dateKey: dateStr));
      }
    }

    // Ordena por data de aproximação (quando disponível)
    list.sort((a, b) {
      final ad = a.closeApproachDate?.millisecondsSinceEpoch ?? 0;
      final bd = b.closeApproachDate?.millisecondsSinceEpoch ?? 0;
      return ad.compareTo(bd);
    });

    return list;
  }

  Future<NEOItem> lookup(String id) async {
    final uri = Uri.parse('$kBaseUrl/neo/$id?api_key=$kNasaApiKey');
    final data = await client.getJson(uri);
    return NEOItem.fromLookup(data);
  }

  Future<BrowseResponse> browse(int page, int size) async {
    final uri =
        Uri.parse('$kBaseUrl/neo/browse?page=$page&size=$size&api_key=$kNasaApiKey');
    final data = await client.getJson(uri);
    final pageInfo = data['page'] as Map<String, dynamic>?;
    final totalPages = (pageInfo?['total_pages'] as num?)?.toInt();

    final neos = (data['near_earth_objects'] as List?) ?? [];
    final list = <NEOItem>[];
    for (final raw in neos) {
      list.add(NEOItem.fromLookup(raw as Map<String, dynamic>));
    }

    return BrowseResponse(items: list, totalPages: totalPages);
  }

  String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
