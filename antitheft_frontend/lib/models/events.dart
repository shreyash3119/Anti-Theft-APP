class DeviceEvent {
  final String id;
  final String deviceId;
  final String type;
  final Map<String, dynamic> payload;
  final String createdAt;

  DeviceEvent({
    required this.id,
    required this.deviceId,
    required this.type,
    required this.payload,
    required this.createdAt,
  });

  factory DeviceEvent.fromMap(Map<String, dynamic> m) => DeviceEvent(
        id: m['id']?.toString() ?? '',
        deviceId: m['device_id']?.toString() ?? '',
        type: m['type']?.toString() ?? '',
        payload: (m['payload'] is Map) ? Map<String, dynamic>.from(m['payload']) : <String, dynamic>{},
        createdAt: m['created_at']?.toString() ?? '',
      );
}
