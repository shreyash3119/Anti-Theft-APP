import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/backend_service.dart';

class DeviceDetailPage extends StatefulWidget {
  final String deviceId;
  const DeviceDetailPage({Key? key, required this.deviceId}) : super(key: key);

  @override
  State<DeviceDetailPage> createState() => _DeviceDetailPageState();
}

class _DeviceDetailPageState extends State<DeviceDetailPage> {
  final supabase = Supabase.instance.client;

  StreamSubscription<List<Map<String, dynamic>>>? _eventsSub;

  bool _loading = false;
  Map<String, dynamic>? _device;
  Map<String, dynamic>? _status;
  List<dynamic> _events = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _refreshAll();
    _subscribeRealtime();
  }

  @override
  void dispose() {
    _eventsSub?.cancel();
    super.dispose();
  }

  void _subscribeRealtime() {
    final stream = supabase
        .from('events')
        .stream(primaryKey: ['id'])
        .eq('device_id', widget.deviceId);

    _eventsSub = stream.listen((rows) {
      if (!mounted) return;
      setState(() => _events = rows);
    });
  }

  Future<void> _refreshAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await Future.wait([
        _loadDevice(),
        _loadEvents(),
        _loadStatus(),
      ]);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadDevice() async {
    final data = await supabase
        .from('devices')
        .select()
        .eq('id', widget.deviceId)
        .maybeSingle();

    if (!mounted) return;
    setState(() => _device = data);
  }

  Future<void> _loadEvents() async {
    final data = await supabase
        .from('events')
        .select()
        .eq('device_id', widget.deviceId)
        .order('created_at', ascending: false)
        .limit(50);

    if (!mounted) return;
    setState(() => _events = data);
  }

  Future<void> _loadStatus() async {
    final res = await BackendService.getDeviceStatus(widget.deviceId);
    if (!mounted) return;

    if (res.isEmpty && res['ok'] == true) {
      setState(() => _status = res['data']);
    }
  }

  Widget _buildHeader() {
    final name = _device?['name'] ?? widget.deviceId;
    final lastSeen = _status?['last_seen'] ?? _device?['last_seen'] ?? '—';
    final isArmed = _status?['is_armed'] == true;
    final isOnline = _status?['is_online'] == true;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(
            isOnline ? 'ONLINE' : 'OFFLINE',
            style: TextStyle(
              color: isOnline ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text('Last seen: $lastSeen'),
          const SizedBox(height: 10),
          Text(
            isArmed ? 'ARMED' : 'DISARMED',
            style: TextStyle(color: isArmed ? Colors.red : Colors.green),
          ),
        ],
      ),
    );
  }

  Widget _buildEvent(dynamic e) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        title: Text(e['type'] ?? 'event'),
        subtitle: Text('${e['payload']}\n${e['created_at'] ?? ''}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Details'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshAll),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : ListView(
                  children: [
                    if (_device != null) _buildHeader(),
                    const Divider(),
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('Recent events', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    if (_events.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text('No events'),
                      )
                    else
                      ..._events.map(_buildEvent),
                  ],
                ),
    );
  }
}
