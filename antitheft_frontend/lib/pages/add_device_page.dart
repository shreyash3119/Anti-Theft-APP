// lib/pages/add_device_page.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/backend_service.dart';

class AddDevicePage extends StatefulWidget {
  const AddDevicePage({Key? key}) : super(key: key);

  @override
  State<AddDevicePage> createState() => _AddDevicePageState();
}

class _AddDevicePageState extends State<AddDevicePage> {
  final _idCtrl = TextEditingController();
  final _secretCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _doClaim() async {
    final id = _idCtrl.text.trim();
    final secret = _secretCtrl.text.trim();
    if (id.isEmpty || secret.isEmpty) {
      setState(() => _error = "Both device id and secret are required");
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });

    final res = await BackendService.claimDevice(id, secret);

    setState(() => _loading = false);

    if (res['ok'] == true || res['success'] == true) {
      // success: navigate back and let parent refresh
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Device claimed')));
      Navigator.pop(context, true);
    } else {
      setState(() => _error = (res['error'] ?? res['message'] ?? 'Claim failed').toString());
    }
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _secretCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Claim Device')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _idCtrl, decoration: const InputDecoration(labelText: 'Device ID')),
            const SizedBox(height: 8),
            TextField(controller: _secretCtrl, decoration: const InputDecoration(labelText: 'Device Secret')),
            const SizedBox(height: 16),
            if (_error != null) Text(_error!, style: TextStyle(color: Colors.red)),
            ElevatedButton(
              onPressed: _loading ? null : _doClaim,
              child: _loading ? CircularProgressIndicator(color: Colors.white) : Text('Claim Device'),
            )
          ],
        ),
      ),
    );
  }
}
