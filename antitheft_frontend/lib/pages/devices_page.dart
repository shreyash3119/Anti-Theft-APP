// lib/pages/devices_page.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/backend_service.dart';
import '../services/auth_service.dart';
import 'device_detail_page.dart';
import 'add_device_page.dart';
import 'login_page.dart';

class DevicesPage extends StatefulWidget {
  const DevicesPage({super.key});

  @override
  State<DevicesPage> createState() => _DevicesPageState();
}

class _DevicesPageState extends State<DevicesPage> {
  final supabase = Supabase.instance.client;

  bool _loading = false;
  bool _signingOut = false;

  List<dynamic> _devices = [];
  String? _error;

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
      if (user == null) {
        throw Exception('Not authenticated');
      }

      final data = await supabase
          .from('devices')
          .select()
          .eq('owner_uid', user.id)
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        _devices = List<dynamic>.from(data);
      });
    } on PostgrestException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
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
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _loading = true);

    final res = await (currentlyArmed
        ? BackendService.disarmDevice(deviceId)
        : BackendService.armDevice(deviceId));

    if (!mounted) return;

    setState(() => _loading = false);

    if (res['ok'] == true || res['success'] == true) {
      await _loadDevices();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Success')),
      );
    } else {
      final message = res['message'] ?? res['error'] ?? 'Operation failed';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message.toString())),
      );
    }
  }

  Widget _buildTile(dynamic d) {
    final id = d['id']?.toString() ?? '—';
    final name = (d['name'] as String?)?.isNotEmpty == true ? d['name'] : id;
    final isArmed = d['is_armed'] == true;
    final lastSeen = d['last_seen']?.toString() ?? '—';

    String phones = '';
    final phoneField = d['phone_numbers'];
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
      subtitle: Text(
        'ID: $id\nLast: $lastSeen\nPhones: $phones',
      ),
      isThreeLine: true,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(isArmed ? Icons.lock : Icons.lock_open),
            onPressed: () => _toggleArm(id, isArmed),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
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
        title: const Text('My Devices'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDevices,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddDevicePage()),
              ).then((_) => _loadDevices());
            },
          ),
          IconButton(
            tooltip: 'Sign Out',
            icon: _signingOut
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout),
            onPressed: _signingOut
                ? null
                : () async {
                    setState(() => _signingOut = true);
                    try {
                      await AuthService.signOut();
                      if (!mounted) return;

                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => const LoginPage(),
                        ),
                        (_) => false,
                      );
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Sign out failed: $e')),
                      );
                    } finally {
                      if (mounted) {
                        setState(() => _signingOut = false);
                      }
                    }
                  },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : _devices.isEmpty
                  ? const Center(child: Text('No devices yet.'))
                  : RefreshIndicator(
                      onRefresh: _loadDevices,
                      child: ListView.separated(
                        itemCount: _devices.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1),
                        itemBuilder: (_, i) =>
                            _buildTile(_devices[i]),
                      ),
                    ),
    );
  }
}
