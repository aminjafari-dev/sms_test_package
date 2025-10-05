import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const SmsTestApp());
}

class SmsTestApp extends StatelessWidget {
  const SmsTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: SmsHomePage());
  }
}

class SmsHomePage extends StatefulWidget {
  const SmsHomePage({super.key});

  @override
  State<SmsHomePage> createState() => _SmsHomePageState();
}

class _SmsHomePageState extends State<SmsHomePage> {
  static const _channel = MethodChannel('sms_getter_package');
  bool _hasPermission = false;
  List<dynamic> _items = const [];
  String _log = '';

  Future<void> _checkPermission() async {
    try {
      final granted = await _channel.invokeMethod<bool>('checkPermission');
      setState(() {
        _hasPermission = granted ?? false;
        _log = 'checkPermission: $_hasPermission';
      });
    } catch (e) {
      setState(() => _log = 'checkPermission error: $e');
    }
  }

  Future<void> _requestPermission() async {
    try {
      final granted = await _channel.invokeMethod<bool>('requestPermission');
      setState(() {
        _hasPermission = granted ?? false;
        _log =
            'requestPermission returned: $_hasPermission (may require retry)';
      });
    } catch (e) {
      setState(() => _log = 'requestPermission error: $e');
    }
  }

  Future<void> _getAllSms() async {
    try {
      final list = await _channel.invokeMethod<List<dynamic>>('getAllSms');
      setState(() {
        _items = list ?? [];
        _log = 'Loaded ${_items.length} messages';
      });
    } catch (e) {
      setState(() => _log = 'getAllSms error: $e');
    }
  }

  Future<void> _getConversations() async {
    try {
      final list = await _channel.invokeMethod<List<dynamic>>(
        'getConversations',
        {'limit': 20, 'offset': 0},
      );
      setState(() {
        _items = list ?? [];
        _log = 'Loaded ${_items.length} conversations';
      });
    } catch (e) {
      setState(() => _log = 'getConversations error: $e');
    }
  }

  Future<void> _getConversationMessages(String threadId) async {
    try {
      final list = await _channel.invokeMethod<List<dynamic>>(
        'getConversationMessages',
        {'threadId': threadId},
      );
      setState(() {
        _items = list ?? [];
        _log = 'Loaded ${_items.length} messages for thread $threadId';
      });
    } catch (e) {
      setState(() => _log = 'getConversationMessages error: $e');
    }
  }

  Future<void> _getMessagesByAddress(String address) async {
    try {
      final list = await _channel.invokeMethod<List<dynamic>>(
        'getMessagesByAddress',
        {'address': address},
      );
      setState(() {
        _items = list ?? [];
        _log = 'Loaded ${_items.length} messages for $address';
      });
    } catch (e) {
      setState(() => _log = 'getMessagesByAddress error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SMS Test')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton(
                  onPressed: _checkPermission,
                  child: const Text('Check Permission'),
                ),
                ElevatedButton(
                  onPressed: _requestPermission,
                  child: const Text('Request Permission'),
                ),
                ElevatedButton(
                  onPressed: _getAllSms,
                  child: const Text('All SMS'),
                ),
                ElevatedButton(
                  onPressed: _getConversations,
                  child: const Text('Conversations'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _log,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              itemCount: _items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = _items[index];
                if (item is Map) {
                  final threadId = item['thread_id']?.toString();
                  final title =
                      item['address']?.toString() ??
                      item['id']?.toString() ??
                      'Item';
                  final subtitle =
                      item['snippet']?.toString() ??
                      item['body']?.toString() ??
                      '';
                  return ListTile(
                    title: Text(title),
                    subtitle: Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: threadId != null
                        ? () => _getConversationMessages(threadId)
                        : null,
                    onLongPress: () {
                      final addr = item['address']?.toString();
                      if (addr != null && addr.isNotEmpty) {
                        _getMessagesByAddress(addr);
                      }
                    },
                  );
                }
                return ListTile(title: Text(item.toString()));
              },
            ),
          ),
        ],
      ),
    );
  }
}
