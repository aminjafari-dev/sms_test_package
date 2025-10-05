import 'package:flutter/material.dart';
import 'package:sms_getter/sms_getter.dart';

void main() {
  runApp(const SmsTestApp());
}

class SmsTestApp extends StatelessWidget {
  const SmsTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SMS Getter Example',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const SmsHomePage(),
    );
  }
}

class SmsHomePage extends StatefulWidget {
  const SmsHomePage({super.key});

  @override
  State<SmsHomePage> createState() => _SmsHomePageState();
}

class _SmsHomePageState extends State<SmsHomePage> {
  bool _hasPermission = false;
  List<SmsMessage> _messages = [];
  List<SmsConversation> _conversations = [];
  String _log = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    try {
      final granted = await SmsGetter.checkPermission();
      setState(() {
        _hasPermission = granted;
        _log = 'Permission: ${granted ? "Granted" : "Not granted"}';
      });
    } catch (e) {
      setState(() => _log = 'Check permission error: $e');
    }
  }

  Future<void> _requestPermission() async {
    try {
      final granted = await SmsGetter.requestPermission();
      setState(() {
        _hasPermission = granted;
        _log = 'Permission request: ${granted ? "Granted" : "Not granted"}';
      });
    } catch (e) {
      setState(() => _log = 'Request permission error: $e');
    }
  }

  Future<void> _getAllSms() async {
    setState(() => _isLoading = true);
    try {
      final messages = await SmsGetter.getAllSms();
      setState(() {
        _messages = messages;
        _log = 'Loaded ${messages.length} SMS messages';
      });
    } catch (e) {
      setState(() => _log = 'Get all SMS error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _getConversations() async {
    setState(() => _isLoading = true);
    try {
      final conversations = await SmsGetter.getConversations(limit: 20);
      setState(() {
        _conversations = conversations;
        _log = 'Loaded ${conversations.length} conversations';
      });
    } catch (e) {
      setState(() => _log = 'Get conversations error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _getConversationMessages(String threadId) async {
    setState(() => _isLoading = true);
    try {
      final messages = await SmsGetter.getConversationMessages(threadId);
      setState(() {
        _messages = messages;
        _log = 'Loaded ${messages.length} messages for thread $threadId';
      });
    } catch (e) {
      setState(() => _log = 'Get conversation messages error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _getMessagesByAddress(String address) async {
    setState(() => _isLoading = true);
    try {
      final messages = await SmsGetter.getMessagesByAddress(address);
      setState(() {
        _messages = messages;
        _log = 'Loaded ${messages.length} messages for $address';
      });
    } catch (e) {
      setState(() => _log = 'Get messages by address error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SMS Getter Example'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Permission status
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: _hasPermission ? Colors.green.shade100 : Colors.red.shade100,
            child: Text(
              'SMS Permission: ${_hasPermission ? "Granted" : "Not granted"}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _hasPermission
                    ? Colors.green.shade800
                    : Colors.red.shade800,
              ),
            ),
          ),

          // Action buttons
          Padding(
            padding: const EdgeInsets.all(16),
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
                if (_hasPermission) ...[
                  ElevatedButton(
                    onPressed: _isLoading ? null : _getAllSms,
                    child: const Text('All SMS'),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _getConversations,
                    child: const Text('Conversations'),
                  ),
                ],
              ],
            ),
          ),

          // Log
          if (_log.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _log,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            ),

          // Loading indicator
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),

          const Divider(),

          // Content
          Expanded(
            child: _messages.isNotEmpty
                ? _buildMessagesList()
                : _conversations.isNotEmpty
                    ? _buildConversationsList()
                    : const Center(child: Text('No data to display')),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList() {
    return ListView.separated(
      itemCount: _messages.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final message = _messages[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: message.isIncoming ? Colors.blue : Colors.green,
            child: Icon(
              message.isIncoming ? Icons.arrow_downward : Icons.arrow_upward,
              color: Colors.white,
              size: 16,
            ),
          ),
          title: Text(message.address),
          subtitle: Text(
            message.body,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatDate(message.dateTime),
                style: const TextStyle(fontSize: 12),
              ),
              if (message.isRead)
                const Icon(Icons.check, size: 16, color: Colors.blue),
            ],
          ),
          onLongPress: () => _getMessagesByAddress(message.address),
        );
      },
    );
  }

  Widget _buildConversationsList() {
    return ListView.separated(
      itemCount: _conversations.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final conversation = _conversations[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.blue,
            child: Text(
              conversation.address.isNotEmpty
                  ? conversation.address[0].toUpperCase()
                  : '?',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          title: Text(conversation.address),
          subtitle: Text(
            conversation.snippet,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Text(
            _formatDate(conversation.dateTime),
            style: const TextStyle(fontSize: 12),
          ),
          onTap: () =>
              _getConversationMessages(conversation.threadId.toString()),
          onLongPress: () => _getMessagesByAddress(conversation.address),
        );
      },
    );
  }

  String _formatDate(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
