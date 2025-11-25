import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../models/sms_settings.dart';
import '../services/storage_service.dart';
import '../services/sms_service.dart';
import 'header_selection_screen.dart';

class SettingsScreen extends StatefulWidget {
  final Function(String)? onSaveForwardNumber;

  const SettingsScreen({Key? key, this.onSaveForwardNumber}) : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final Color _primaryColor = const Color(0xFF1976D2); // Material blue 700
  final StorageService _storageService = StorageService();
  final SmsService _smsService = SmsService();

  late TextEditingController _fromController;
  late TextEditingController _toController;
  late Map<String, bool> _selectedHeaders;
  bool _isActive = false;
  bool _isLoading = true;
  bool _hasPermissions = false;

  @override
  void initState() {
    super.initState();
    _fromController = TextEditingController();
    _toController = TextEditingController();
    _selectedHeaders = SmsSettings.getDefaultHeaders();
    _loadSettings();
    _checkPermissions();
  }

  Future<void> _loadSettings() async {
    final settings = await _storageService.getSettings();
    setState(() {
      _fromController.text = settings.fromNumber;
      _toController.text = settings.toNumber;
      _isActive = settings.isActive;
      _selectedHeaders = settings.selectedHeaders;
      _isLoading = false;
    });
  }

  Future<void> _checkPermissions() async {
    final hasPermissions = await _smsService.hasSmsPermissions();
    setState(() {
      _hasPermissions = hasPermissions;
    });
  }

  Future<void> _requestPermissions() async {
    final granted = await _smsService.requestSmsPermissions();
    setState(() {
      _hasPermissions = granted;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            granted
                ? 'SMS permissions granted'
                : 'SMS permissions denied',
          ),
        ),
      );
    }
  }

  Future<void> _saveSettings() async {
    if (_formKey.currentState!.validate()) {
      final settings = SmsSettings(
        fromNumber: _fromController.text.trim(),
        toNumber: _toController.text.trim(),
        isActive: _isActive,
        selectedHeaders: _selectedHeaders,
      );

      await _storageService.saveSettings(settings);

      if (widget.onSaveForwardNumber != null &&
          _toController.text.trim().isNotEmpty) {
        await widget.onSaveForwardNumber!(_toController.text.trim());
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved successfully')),
        );
      }
    }
  }

  void _onHeadersUpdated(Map<String, bool> updatedHeaders) {
    setState(() {
      _selectedHeaders = updatedHeaders;
    });
  }

  Widget _buildPermissionsCard() {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  CupertinoIcons.lock_shield_fill,
                  color: _primaryColor,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  'App Permissions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: _primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  _hasPermissions
                      ? Icons.check_circle_rounded
                      : Icons.warning_amber_rounded,
                  color: _hasPermissions
                      ? Colors.green.shade600
                      : Colors.red.shade600,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _hasPermissions
                        ? 'SMS read/send permissions granted.'
                        : 'SMS read/send permissions are required for forwarding.',
                    style: TextStyle(
                      color: _hasPermissions
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _requestPermissions,
                icon: const Icon(Icons.security_rounded),
                label: const Text('Request Permissions'),
                style: FilledButton.styleFrom(
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeadersCard() {
    final selectedCount = _selectedHeaders.entries.where((e) => e.value).length;
    
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(CupertinoIcons.list_bullet, color: _primaryColor),
                const SizedBox(width: 8),
                Text(
                  'SMS Headers',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: _primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Selected headers: $selectedCount',
              style: TextStyle(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            if (selectedCount > 0) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _selectedHeaders.entries
                    .where((entry) => entry.value)
                    .take(5) // Show first 5 selected headers
                    .map((entry) => Chip(
                          label: Text(
                            entry.key,
                            style: const TextStyle(fontSize: 12),
                          ),
                          backgroundColor: _primaryColor.withOpacity(0.1),
                          visualDensity: VisualDensity.compact,
                        ))
                    .toList(),
              ),
              if (selectedCount > 5) ...[
                const SizedBox(height: 8),
                Text(
                  '+ ${selectedCount - 5} more...',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ] else ...[
              Text(
                'No headers selected. SMS forwarding will not work.',
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HeaderSelectionScreen(
                        selectedHeaders: _selectedHeaders,
                        onHeadersUpdated: _onHeadersUpdated,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.settings),
                label: const Text('Configure Headers'),
                style: FilledButton.styleFrom(
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 20),
      child: FilledButton(
        onPressed: _saveSettings,
        style: FilledButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.save_rounded, size: 22),
            SizedBox(width: 10),
            Text(
              'Save Settings',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('SMS Forwarder'),
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Forwarder Settings'),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPermissionsCard(),
              _buildHeadersCard(),
              const SizedBox(height: 25),
              Row(
                children: [
                  Icon(CupertinoIcons.phone_arrow_down_left,
                      color: _primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    'Forwarding Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: _primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _fromController,
                decoration: InputDecoration(
                  labelText: 'Your Phone Number (From)',
                  hintText: 'e.g., +251912345678',
                  prefixIcon: Icon(Icons.phone_android_rounded,
                      color: _primaryColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(
                      vertical: 18, horizontal: 12),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value == null || value.isEmpty
                        ? 'Please enter your phone number'
                        : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _toController,
                decoration: InputDecoration(
                  labelText: 'Forward To Number',
                  hintText: 'e.g., +251987654321',
                  prefixIcon: Icon(Icons.phone_forwarded_rounded,
                      color: _primaryColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(
                      vertical: 18, horizontal: 12),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value == null || value.isEmpty
                        ? 'Please enter the forward number'
                        : null,
              ),
              const SizedBox(height: 25),
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                child: SwitchListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  title: const Text(
                    'Enable SMS Forwarding',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    _isActive
                        ? 'Status: Active and listening'
                        : 'Status: Inactive',
                    style: TextStyle(
                      color: _isActive
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  value: _isActive,
                  onChanged: _hasPermissions
                      ? (value) {
                          setState(() {
                            _isActive = value;
                          });
                        }
                      : null,
                  activeColor: _primaryColor,
                  secondary: Icon(
                    _isActive
                        ? Icons.power_rounded
                        : Icons.power_off_rounded,
                    color: _isActive ? _primaryColor : Colors.grey,
                  ),
                ),
              ),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }
}