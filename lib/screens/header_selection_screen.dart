import 'package:flutter/material.dart';
import '../models/sms_settings.dart';

class HeaderSelectionScreen extends StatefulWidget {
  final Map<String, bool> selectedHeaders;
  final Function(Map<String, bool>) onHeadersUpdated;

  const HeaderSelectionScreen({
    Key? key,
    required this.selectedHeaders,
    required this.onHeadersUpdated,
  }) : super(key: key);

  @override
  _HeaderSelectionScreenState createState() => _HeaderSelectionScreenState();
}

class _HeaderSelectionScreenState extends State<HeaderSelectionScreen> {
  late Map<String, bool> _selectedHeaders;
  final TextEditingController _customHeaderController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedHeaders = Map<String, bool>.from(widget.selectedHeaders);
  }

  void _toggleHeader(String header, bool value) {
    setState(() {
      _selectedHeaders[header] = value;
    });
    widget.onHeadersUpdated(_selectedHeaders);
  }

  void _addCustomHeader() {
    final customHeader = _customHeaderController.text.trim();
    if (customHeader.isNotEmpty && !_selectedHeaders.containsKey(customHeader)) {
      setState(() {
        _selectedHeaders[customHeader] = true;
      });
      _customHeaderController.clear();
      widget.onHeadersUpdated(_selectedHeaders);
      FocusScope.of(context).unfocus();
    }
  }

  void _removeHeader(String header) {
    setState(() {
      _selectedHeaders.remove(header);
    });
    widget.onHeadersUpdated(_selectedHeaders);
  }

  Widget _buildHeaderItem(String header, bool isSelected) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        leading: Icon(
          isSelected ? Icons.check_box : Icons.check_box_outline_blank,
          color: isSelected ? Colors.blue : Colors.grey,
        ),
        title: Text(
          header,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.blue : Colors.black87,
          ),
        ),
        trailing: _isCustomHeader(header)
            ? IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _removeHeader(header),
              )
            : null,
        onTap: () => _toggleHeader(header, !isSelected),
      ),
    );
  }

  bool _isCustomHeader(String header) {
    final defaultHeaders = SmsSettings.getDefaultHeaders().keys.toList();
    return !defaultHeaders.contains(header);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Bank Headers'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Custom Header Input
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _customHeaderController,
                    decoration: InputDecoration(
                      labelText: 'Add Custom Bank Header',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: _addCustomHeader,
                      ),
                    ),
                    onSubmitted: (_) => _addCustomHeader,
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select which bank SMS headers to monitor for credit transactions:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Only credit transactions (received money) will be forwarded',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              children: _selectedHeaders.entries.map((entry) {
                return _buildHeaderItem(entry.key, entry.value);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _customHeaderController.dispose();
    super.dispose();
  }
}