class Cycle {
  final String id;
  final String name;
  final String? startDate;
  final String? endDate;
  final String status;
  final int totalChicks;
  final int currentBirds;
  final int mortalityCount;
  final String? growerId;
  final String? farmName;
  final String? farmLocation;

  Cycle({
    required this.id,
    required this.name,
    this.startDate,
    this.endDate,
    this.status = 'Active',
    this.totalChicks = 0,
    this.currentBirds = 0,
    this.mortalityCount = 0,
    this.growerId,
    this.farmName,
    this.farmLocation,
  });

  factory Cycle.fromJson(Map<String, dynamic> json) {
    final status = (json['status'] ?? 'active').toString().toLowerCase();
    return Cycle(
      id: json['id'] ?? '',
      name: json['farms'] != null
          ? '${json['farms']['name']} - Cycle'
          : (json['name'] ?? 'Unknown'),
      startDate: json['start_date'],
      endDate: json['end_date'],
      status: status == 'completed' ? 'Completed' : status == 'active' ? 'Active' : 'New',
      totalChicks: json['total_chicks'] ?? 0,
      currentBirds: json['current_birds'] ?? 0,
      mortalityCount: json['mortality_count'] ?? 0,
      growerId: json['grower_id'],
      farmName: json['farms']?['name'],
      farmLocation: json['farms']?['location'],
    );
  }

  double get survivalRate {
    if (totalChicks == 0) return 0;
    return (currentBirds / totalChicks) * 100;
  }
}

class Grower {
  final String id;
  final String name;
  final String? owner;
  final String? location;
  final String? phone;
  final String? email;
  final String? address;

  Grower({
    required this.id,
    required this.name,
    this.owner,
    this.location,
    this.phone,
    this.email,
    this.address,
  });

  factory Grower.fromJson(Map<String, dynamic> json) {
    return Grower(
      id: json['id'] ?? '',
      name: json['farms']?['name'] ?? json['name'] ?? 'Unknown Farm',
      owner: json['users']?['full_name'],
      location: json['farms']?['location'] ?? json['location'],
      phone: json['users']?['email'] ?? json['phone'],
      email: json['users']?['email'] ?? json['email'],
      address: json['address'],
    );
  }
}

class CycleEvent {
  final String id;
  final String cycleName;
  final String cycleId;
  final String title;
  final DateTime date;
  final String type;
  final String status;
  final String? description;
  final int dayInCycle;

  CycleEvent({
    required this.id,
    required this.cycleName,
    required this.cycleId,
    required this.title,
    required this.date,
    required this.type,
    required this.status,
    this.description,
    required this.dayInCycle,
  });
}
