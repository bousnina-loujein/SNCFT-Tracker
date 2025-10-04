class Train {
  final String id;
  final String name;
  final String number; // unique in your backend
  final String status; // 'active' | 'inactive' | ...
  final double latitude;
  final double longitude;
  final DateTime? lastUpdate;
  final bool deleted;

  Train({
    required this.id,
    required this.name,
    required this.number,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.lastUpdate,
    required this.deleted,
  });

  factory Train.fromJson(Map<String, dynamic> j) {
    return Train(
      id: j['_id']?.toString() ?? '',
      name: (j['name'] ?? '').toString(),
      number: (j['number'] ?? '').toString(),
      status: (j['status'] ?? 'inactive').toString(),
      latitude: (j['latitude'] ?? 0).toDouble(),
      longitude: (j['longitude'] ?? 0).toDouble(),
      lastUpdate: j['lastUpdate'] != null ? DateTime.tryParse(j['lastUpdate'].toString()) : null,
      deleted: (j['deleted'] ?? false) == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'number': number,
        'status': status,
        'latitude': latitude,
        'longitude': longitude,
        // lastUpdate and deleted are managed server-side in your service
      };

  Train copyWith({
    String? name,
    String? number,
    String? status,
    double? latitude,
    double? longitude,
  }) {
    return Train(
      id: id,
      name: name ?? this.name,
      number: number ?? this.number,
      status: status ?? this.status,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      lastUpdate: lastUpdate,
      deleted: deleted,
    );
  }
}
