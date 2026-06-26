/// Property model matching /api/v1/properties responses.
class PropertyModel {
  final String id;
  final String name;
  final String location;
  final String? description;
  final String? unitType;
  final String? rentDueDateType;
  final int? rentDueDay;
  final bool? vatEnabled;
  final double? vatRate;
  final String? vatTreatment;
  final List<UnitModel> units;
  final String? createdAt;

  PropertyModel({
    required this.id,
    required this.name,
    required this.location,
    this.description,
    this.unitType,
    this.rentDueDateType,
    this.rentDueDay,
    this.vatEnabled,
    this.vatRate,
    this.vatTreatment,
    this.units = const [],
    this.createdAt,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    final unitsList = json['units'] as List<dynamic>? ?? [];
    return PropertyModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      location: json['location'] as String? ?? '',
      description: json['description'] as String?,
      unitType: json['unitType'] as String?,
      rentDueDateType: json['rentDueDateType'] as String?,
      rentDueDay: json['rentDueDay'] as int?,
      vatEnabled: json['vatEnabled'] as bool?,
      vatRate: (json['vatRate'] as num?)?.toDouble(),
      vatTreatment: json['vatTreatment'] as String?,
      units: unitsList.map((e) => UnitModel.fromJson(e as Map<String, dynamic>)).toList(),
      createdAt: json['createdAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'location': location,
      'description': description,
      'unitType': unitType,
      'rentDueDateType': rentDueDateType,
      'rentDueDay': rentDueDay,
      'vatEnabled': vatEnabled,
      'vatRate': vatRate,
      'vatTreatment': vatTreatment,
      'units': units.map((u) => u.toJson()).toList(),
    };
  }

  String get classification => unitType ?? 'RESIDENTIAL';
  int get totalUnits => units.length;
  String get formattedDate {
    if (createdAt == null) return '';
    try {
      final date = DateTime.parse(createdAt!);
      return '${date.month}/${date.day}/${date.year}';
    } catch (_) {
      return createdAt!;
    }
  }
}

class UnitModel {
  final String id;
  final String unitNumber;
  final double? areaSqFt;
  final String? floor;
  final Map<String, dynamic>? unitDetails;
  final Map<String, dynamic>? assignedAgent;
  final String? status;
  final bool _isOccupiedFlag;

  UnitModel({
    required this.id,
    required this.unitNumber,
    this.areaSqFt,
    this.floor,
    this.unitDetails,
    this.assignedAgent,
    this.status,
    bool isOccupiedFlag = false,
  }) : _isOccupiedFlag = isOccupiedFlag;

  factory UnitModel.fromJson(Map<String, dynamic> json) {
    return UnitModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      unitNumber: json['unitNumber'] as String? ?? '',
      areaSqFt: (json['areaSqFt'] as num?)?.toDouble(),
      floor: json['floor'] as String?,
      unitDetails: json['unitDetails'] as Map<String, dynamic>?,
      assignedAgent: json['assignedAgent'] as Map<String, dynamic>?,
      status: json['status'] as String?,
      isOccupiedFlag: json['isOccupied'] as bool? ?? json['hasTenant'] as bool? ?? (json['tenant'] != null || json['activeLease'] != null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'unitNumber': unitNumber,
      'areaSqFt': areaSqFt,
      'floor': floor,
      'unitDetails': unitDetails ?? {},
    };
  }

  String get agentName => assignedAgent?['fullName'] as String? ?? 'N/A';
  bool get isOccupied => _isOccupiedFlag || status?.toUpperCase() == 'OCCUPIED';
}
