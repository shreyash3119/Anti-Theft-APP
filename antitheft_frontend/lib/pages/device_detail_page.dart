// lib/pages/device_detail_page.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:postgrest/postgrest.dart'; // for PostgrestException
import '../services/backend_service.dart';

class DeviceDetailPage extends StatefulWidget {
  final String deviceId;
  const DeviceDetailPage({Key? key, required this.deviceId}) : super(key: key);

  @override
  State<DeviceDetailPage> createState() => _DeviceDetailPageState();
}

class _DeviceDetailPageState extends State<DeviceDetailPage> {
  final supabase = Supabase.instance.client;

  StreamSubscription<dynamic>? _eventsSub;

  bool _loading = false;
  Map<String, dynamic>? _device;
  List<dynamic> _events = [];
  String? _error;
  Map<String, dynamic>? _status;

  @override
  void initState() {
    super.initState();
    _refreshAll();
    _subscribeRealtime();
  }

  @override
  void dispose() {
    _eventsSub?.cancel();
    _eventsSub = null;
    super.dispose();
  }

  void _subscribeRealtime() {
    try {
      // Use supabase.from(...).stream(...) which is stable across SDK versions.
      // primaryKey: ['id'] required so Supabase can diff rows.
      final stream = supabase
          .from('events')
          .stream(primaryKey: ['id'])
          .eq('device_id', widget.deviceId);

      _eventsSub = stream.listen((rows) {
        // The stream usually emits List<Map<String, dynamic>>; cast defensively.
        if (!mounted) return;
        try {
          if (rows is List) {
            setState(() => _events = rows.cast<dynamic>());
          }
        } catch (_) {}
      }, onError: (err) {
        // ignore realtime errors (optionally log)
      });
    } catch (e) {
      // subscription failed — ignore (we still fetch events via REST)
    }
  }

  Future<void> _refreshAll() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await Future.wait([_loadDevice(), _loadEvents(), _loadStatus()]);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadDevice() async {
    try {
      final data = await supabase.from('devices').select().eq('id', widget.deviceId).maybeSingle();
      if (!mounted) return;
      setState(() => _device = (data as Map<String, dynamic>?)?.cast<String, dynamic>());
    } on PostgrestException catch (e) {
      throw Exception(e.message ?? 'DB error (${e.code})');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> _loadEvents() async {
    try {
      final data = await supabase
          .from('events')
          .select()
          .eq('device_id', widget.deviceId)
          .order('created_at', ascending: false)
          .limit(50);
      if (!mounted) return;
      setState(() => _events = (data as List?)?.cast<dynamic>() ?? []);
    } on PostgrestException catch (e) {
      throw Exception(e.message ?? 'DB error (${e.code})');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> _loadStatus() async {
    try {
      final res = await BackendService.getDeviceStatus(widget.deviceId);
      if (res != null && res['ok'] == true && res['data'] != null) {
        if (!mounted) return;
        setState(() => _status = Map<String, dynamic>.from(res['data'] as Map));
      } else {
        if (mounted) setState(() => _status = null);
      }
    } catch (e) {
      if (mounted) setState(() => _status = null);
    }
  }

  Future<void> _toggleAlarm(bool turnOn) async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final res = turnOn ? await BackendService.alarmOn(widget.deviceId) : await BackendService.alarmOff(widget.deviceId);
      final ok = res != null && (res['ok'] == true || res['success'] == true);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'OK' : (res?['error'] ?? 'Failed').toString())));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: ${e.toString()}')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleArmDevice(bool arm) async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final res = arm ? await BackendService.armDevice(widget.deviceId) : await BackendService.disarmDevice(widget.deviceId);
      final ok = res != null && (res['ok'] == true || res['success'] == true);
      if (ok) {
        await _loadDevice();
        await _loadStatus();
      }
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? (arm ? 'Armed' : 'Disarmed') : (res?['error'] ?? 'Failed').toString())));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: ${e.toString()}')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildHeader() {
    final name = (_device?['name'] as String?)?.isNotEmpty == true ? _device!['name'] as String : widget.deviceId;
    final lastSeen = _device?['last_seen'] ?? _status?['last_seen'] ?? '—';
    final isArmed = (_device?['is_armed'] ?? _status?['is_armed'] ?? false) == true;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            subtitle: Text('Last seen: $lastSeen'),
          ),
          const SizedBox(height: 6),
          Center(
            child: Column(
              children: [
                Text(isArmed ? 'ARMED' : 'DISARMED', style: TextStyle(color: isArmed ? Colors.red : Colors.green)),
                const SizedBox(height: 8),
                // Wrap allows buttons to flow onto the next line on small screens
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: _loading ? null : () => _toggleArmDevice(!isArmed),
                      child: Text(isArmed ? 'Disarm' : 'Arm'),
                    ),
                    ElevatedButton(
                      onPressed: _loading ? null : () => _toggleAlarm(true),
                      child: const Text('Alarm ON'),
                    ),
                    ElevatedButton(
                      onPressed: _loading ? null : () => _toggleAlarm(false),
                      child: const Text('Alarm OFF'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventTile(dynamic e) {
    final t = e is Map ? (e['type'] ?? 'event') : 'event';
    final payload = (e is Map) ? (e['payload'] ?? {}) : {};
    final ts = (e is Map) ? (e['created_at'] ?? (payload is Map ? payload['ts'] : null) ?? '') : '';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      child: ListTile(
        title: Text(t.toString()),
        subtitle: Text('${payload.toString()}\n$ts'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    return Scaffold(
      appBar: AppBar(
        title: Text('Device ${widget.deviceId}'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshAll)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : SafeArea(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(0, 0, 0, bottomInset + 24),
                    children: [
                      if (_device != null) _buildHeader(),
                      if (_status != null)
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Card(
                            child: ListTile(
                              title: const Text('Live status'),
                              subtitle: Text(
                                'Battery: ${_status!['battery'] ?? '—'}\n'
                                'Signal: ${_status!['gsm_signal'] ?? '—'}\n'
                                'Last update: ${_status!['updated_at'] ?? '—'}',
                              ),
                            ),
                          ),
                        ),
                      const Divider(),
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text('Recent events', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      if (_events.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          child: Text('No recent events.'),
                        )
                      else
                        // Show event cards as a Column (ListView is already the outer scroll)
                        Column(
                          children: _events.map((e) => _buildEventTile(e)).toList(),
                        ),
                    ],
                  ),
                ),
    );
  }
}
