class Device {
  final String id;
  final String? name;
  final bool isArmed;
  final String? lastSeen;
  final List<String>? phoneNumbers;

  Device({
    required this.id,
    this.name,
    required this.isArmed,
    this.lastSeen,
    this.phoneNumbers,
  });

  factory Device.fromMap(Map<String, dynamic> m) => Device(
    id: m['id'] ?? '',
    name: m['name'],
    isArmed: m['is_armed'] == true,
    lastSeen: m['last_seen']?.toString(),
    phoneNumbers: m['phone_numbers'] is List
        ? List<String>.from(m['phone_numbers'])
        : (m['phone_numbers'] != null
              ? (m['phone_numbers']
                    .toString()
                    .split(',')
                    .map((s) => s.trim())
                    .toList())
              : null),
  );
}
