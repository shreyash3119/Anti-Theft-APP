// lib/pages/devices_page.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:postgrest/postgrest.dart'; // for PostgrestException
import '../services/backend_service.dart';
import 'device_detail_page.dart';
import 'add_device_page.dart';
import 'package:antitheft_frontend/services/auth_service.dart';
import 'package:antitheft_frontend/pages/login_page.dart';

class DevicesPage extends StatefulWidget {
  const DevicesPage({Key? key}) : super(key: key);

  @override
  State<DevicesPage> createState() => _DevicesPageState();
}

class _DevicesPageState extends State<DevicesPage> {
  final supabase = Supabase.instance.client;
  bool _loading = false;
  List<dynamic> _devices = [];
  String? _error;
  bool _signingOut = false;

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  Future<void> _loadDevices() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception('Not authenticated');

      // In supabase v2 the query returns the data directly and will throw on error
      final data = await supabase
          .from('devices')
          .select()
          .eq('owner_uid', user.id)
          .order('created_at', ascending: false);

      // data should be a List (or null). Normalize to an empty list if null.
      setState(() {
        _devices = (data is List) ? List<dynamic>.from(data) : <dynamic>[];
      });
    } on PostgrestException catch (e) {
      // PostgrestException contains useful info (code/message/details)
      setState(() {
        _error = e.message ?? 'Database error (${e.code})';
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _toggleArm(String deviceId, bool currentlyArmed) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(currentlyArmed ? 'Disarm device?' : 'Arm device?'),
        content: Text(
          'Are you sure you want to ${currentlyArmed ? 'disarm' : 'arm'} this device?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Yes'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _loading = true);
    final res = await (currentlyArmed
        ? BackendService.disarmDevice(deviceId)
        : BackendService.armDevice(deviceId));

    setState(() => _loading = false);

    // keep your flexible response-checking for BackendService
    if (res['ok'] == true || (res['ok'] == null && res['success'] == true)) {
      await _loadDevices(); // optimistic refresh
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Success')));
    } else {
      final message = res['message'] ?? res['error'] ?? 'Operation failed';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message.toString())));
    }
  }

  Widget _buildTile(dynamic d) {
    final id = d['id']?.toString() ?? '—';
    final name = (d['name'] as String?)?.isNotEmpty == true
        ? d['name'] as String
        : id;
    final isArmed = d['is_armed'] == true;
    final lastSeen = d['last_seen']?.toString() ?? '—';

    // phone_numbers might be stored as a Postgres array -> arrive as List<dynamic>
    String phones = '';
    final dynamic phoneField = d['phone_numbers'];
    if (phoneField is List) {
      phones = phoneField
          .map((p) => p?.toString() ?? '')
          .where((s) => s.isNotEmpty)
          .join(', ');
    } else if (phoneField != null) {
      phones = phoneField.toString();
    }

    return ListTile(
      title: Text(name),
      subtitle: Text('ID: $id\nLast: $lastSeen\nPhones: $phones'),
      isThreeLine: true,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(isArmed ? Icons.lock : Icons.lock_open),
            onPressed: () => _toggleArm(id, isArmed),
          ),
          IconButton(
            icon: Icon(Icons.chevron_right),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DeviceDetailPage(deviceId: id),
                ),
              ).then((_) => _loadDevices());
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Devices'),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: _loadDevices),
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddDevicePage()),
            ).then((_) => _loadDevices()),
          ),
          IconButton(
            icon: _signingOut
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout),
            tooltip: "Sign Out",
            onPressed: _signingOut
                ? null
                : () async {
                    setState(() => _signingOut = true);
                    try {
                      await AuthService.signOut();
                      // verify session cleared
                      if (supabase.auth.currentUser != null) {
                        throw Exception('Session still active after sign out.');
                      }
                      if (!mounted) return;
                      // Remove all routes and go to login (ensure /login exists)
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (ctx) => LoginPage()),
                        (route) => false,
                      );
                    } catch (e, st) {
                      debugPrint('Sign out failed: $e\n$st');
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Sign out failed: ${e.toString()}'),
                          ),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _signingOut = false);
                    }
                  },
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text('Error: $_error'))
          : _devices.isEmpty
          ? Center(child: Text('No devices yet.'))
          : RefreshIndicator(
              onRefresh: _loadDevices,
              child: ListView.separated(
                itemCount: _devices.length,
                separatorBuilder: (_, __) => Divider(height: 1),
                itemBuilder: (_, i) => _buildTile(_devices[i]),
              ),
            ),
    );
  }
}
