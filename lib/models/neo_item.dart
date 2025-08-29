// lib/models/neo_item.dart
class NEOItem {
  final String id;
  final String name;
  final DateTime? closeApproachDate;
  final bool hazardous;
  final double? velocityKmS;
  final double? missDistanceKm;
  final double? absMagnitudeH;
  final double? estDiameterMinM;
  final double? estDiameterMaxM;

  NEOItem({
    required this.id,
    required this.name,
    required this.closeApproachDate,
    required this.hazardous,
    this.velocityKmS,
    this.missDistanceKm,
    this.absMagnitudeH,
    this.estDiameterMinM,
    this.estDiameterMaxM,
  });

  /// Fabrica genérica usada tanto por feed quanto por lookup.
  factory NEOItem.fromMap(Map<String, dynamic> m, {String? dateKey}) {
    DateTime? cadDate;
    double? vel;
    double? missKm;

    final List<dynamic> cadList = (m['close_approach_data'] as List?) ?? [];
    Map<String, dynamic>? chosen;

    // Tenta achar CAD que corresponda à dateKey e orbitando a Earth
    if (dateKey != null) {
      for (final el in cadList.cast<Map<String, dynamic>?>()) {
        if (el == null) continue;
        if (el['close_approach_date'] == dateKey && el['orbiting_body'] == 'Earth') {
          chosen = el;
          break;
        }
      }
    }

    // Se não achou por dateKey, pega o primeiro que orbita a Earth
    if (chosen == null) {
      for (final el in cadList.cast<Map<String, dynamic>?>()) {
        if (el == null) continue;
        if (el['orbiting_body'] == 'Earth') {
          chosen = el;
          break;
        }
      }
    }

    if (chosen != null) {
      final cadDateStr = chosen['close_approach_date'] as String?;
      if (cadDateStr != null) cadDate = DateTime.tryParse(cadDateStr);

      final rv = chosen['relative_velocity'] as Map<String, dynamic>?;
      if (rv != null) {
        vel = double.tryParse('${rv['kilometers_per_second']}');
      }

      final md = chosen['miss_distance'] as Map<String, dynamic>?;
      if (md != null) {
        missKm = double.tryParse('${md['kilometers']}');
      }
    }

    final diamMeters = (m['estimated_diameter'] as Map<String, dynamic>?)?['meters']
        as Map<String, dynamic>?;
    final minM = diamMeters != null ? (diamMeters['estimated_diameter_min'] as num?) : null;
    final maxM = diamMeters != null ? (diamMeters['estimated_diameter_max'] as num?) : null;

    return NEOItem(
      id: '${m['id']}',
      name: '${m['name']}',
      closeApproachDate: cadDate,
      hazardous: (m['is_potentially_hazardous_asteroid'] == true),
      velocityKmS: vel,
      missDistanceKm: missKm,
      absMagnitudeH:
          m['absolute_magnitude_h'] is num ? (m['absolute_magnitude_h'] as num).toDouble() : null,
      estDiameterMinM: minM?.toDouble(),
      estDiameterMaxM: maxM?.toDouble(),
    );
  }

  /// Conveniência para lookup (retorna a mesma coisa que fromMap)
  factory NEOItem.fromLookup(Map<String, dynamic> m) => NEOItem.fromMap(m);
}
