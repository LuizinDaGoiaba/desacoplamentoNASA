// lib/controllers/neo_controller.dart
import '../models/neo_item.dart';
import '../services/nasa_service.dart';

class NeoController {
  final NasaService service;
  NeoController(this.service);

  /// Retorna lista de NEOs no intervalo de 7 dias a partir de `start`
  Future<List<NEOItem>> getFeed(DateTime start) async {
    final end = start.add(const Duration(days: 6));
    return await service.fetchFeed(start, end);
  }

  Future<NEOItem> getById(String id) => service.lookup(id);

  Future<BrowseResponse> getBrowse(int page, int size) => service.browse(page, size);
}
