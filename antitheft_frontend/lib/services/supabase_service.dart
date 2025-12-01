import 'package:supabase_flutter/supabase_flutter.dart';
final supabase = Supabase.instance.client;

Future<List<Map<String, dynamic>>> fetchDevicesForCurrentUser() async {
  final user = supabase.auth.currentUser;
  if (user == null) return [];

  try {
    final data = await supabase
        .from('devices')
        .select('id, name, is_armed, last_seen, phone_numbers')
        .eq('owner_uid', user.id)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data as List);
  } catch (e) {
    throw Exception('Failed to fetch devices: $e');
  }
}
Future<List<Map<String, dynamic>>> fetchEventsForDevices(
    List<String> deviceIds, {int limit = 50}) async {
  if (deviceIds.isEmpty) return [];

  try {
    final data = await supabase
        .from('events')
        .select('id, device_id, type, payload, created_at')
        .filter('device_id', 'in', deviceIds)
        .order('created_at',ascending: false)
        .limit(limit);

    return List<Map<String, dynamic>>.from(data as List);
  } catch (e) {
    throw Exception('Failed to fetch events: $e');
  }
}


RealtimeChannel createEventsChannelForDevices(
  List<String> deviceIds,
  void Function(Map<String, dynamic>) onInsert,
) {
  final deviceIdSet = deviceIds.toSet();

  final channel = supabase.channel(
    'events_channel_${supabase.auth.currentUser?.id ?? DateTime.now().millisecondsSinceEpoch}',
  );

  channel
      .onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'events',
        callback: (payload) {
          // payload.newRecord is non-nullable in this SDK version
          final Map<String, dynamic> row = payload.newRecord;

          final deviceId = row['device_id']?.toString();
          if (deviceId != null && deviceIdSet.contains(deviceId)) {
            onInsert(row);
          }
        },
      )
      .subscribe();

  return channel;
}
