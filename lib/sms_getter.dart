import 'package:flutter/services.dart';

/// A Flutter plugin to read SMS messages from Android devices
class SmsGetter {
  static const MethodChannel _channel = MethodChannel('sms_getter_package');

  /// Check if READ_SMS permission is granted
  static Future<bool> checkPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('checkPermission');
      return result ?? false;
    } catch (e) {
      throw SmsGetterException('Failed to check permission: $e');
    }
  }

  /// Request READ_SMS permission
  static Future<bool> requestPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestPermission');
      return result ?? false;
    } catch (e) {
      throw SmsGetterException('Failed to request permission: $e');
    }
  }

  /// Get all SMS messages
  static Future<List<SmsMessage>> getAllSms() async {
    try {
      final List<dynamic> result = await _channel.invokeMethod<List<dynamic>>(
        'getAllSms',
      );
      return result
          .map((item) => SmsMessage.fromMap(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      throw SmsGetterException('Failed to get all SMS: $e');
    }
  }

  /// Get SMS conversations with pagination
  static Future<List<SmsConversation>> getConversations({
    int limit = 0,
    int offset = 0,
  }) async {
    try {
      final List<dynamic> result = await _channel.invokeMethod<List<dynamic>>(
        'getConversations',
        {'limit': limit, 'offset': offset},
      );
      return result
          .map(
            (item) => SmsConversation.fromMap(Map<String, dynamic>.from(item)),
          )
          .toList();
    } catch (e) {
      throw SmsGetterException('Failed to get conversations: $e');
    }
  }

  /// Get messages for a specific conversation thread
  static Future<List<SmsMessage>> getConversationMessages(
    String threadId,
  ) async {
    try {
      final List<dynamic> result = await _channel.invokeMethod<List<dynamic>>(
        'getConversationMessages',
        {'threadId': threadId},
      );
      return result
          .map((item) => SmsMessage.fromMap(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      throw SmsGetterException('Failed to get conversation messages: $e');
    }
  }

  /// Get messages from a specific phone number/address
  static Future<List<SmsMessage>> getMessagesByAddress(String address) async {
    try {
      final List<dynamic> result = await _channel.invokeMethod<List<dynamic>>(
        'getMessagesByAddress',
        {'address': address},
      );
      return result
          .map((item) => SmsMessage.fromMap(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      throw SmsGetterException('Failed to get messages by address: $e');
    }
  }
}

/// SMS message model
class SmsMessage {
  final String id;
  final String address;
  final String body;
  final int date;
  final int dateSent;
  final int type;
  final int read;
  final int? threadId;

  SmsMessage({
    required this.id,
    required this.address,
    required this.body,
    required this.date,
    required this.dateSent,
    required this.type,
    required this.read,
    this.threadId,
  });

  factory SmsMessage.fromMap(Map<String, dynamic> map) {
    return SmsMessage(
      id: map['id']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      body: map['body']?.toString() ?? '',
      date: map['date'] ?? 0,
      dateSent: map['dateSent'] ?? 0,
      type: map['type'] ?? 0,
      read: map['read'] ?? 0,
      threadId: map['threadId'],
    );
  }

  /// Returns true if this is an incoming message
  bool get isIncoming => type == 1;

  /// Returns true if this is an outgoing message
  bool get isOutgoing => type == 2;

  /// Returns true if message has been read
  bool get isRead => read == 1;

  /// Returns formatted date as DateTime
  DateTime get dateTime => DateTime.fromMillisecondsSinceEpoch(date);
}

/// SMS conversation model
class SmsConversation {
  final int id;
  final int threadId;
  final String address;
  final int date;
  final String snippet;

  SmsConversation({
    required this.id,
    required this.threadId,
    required this.address,
    required this.date,
    required this.snippet,
  });

  factory SmsConversation.fromMap(Map<String, dynamic> map) {
    return SmsConversation(
      id: map['_id'] ?? 0,
      threadId: map['thread_id'] ?? 0,
      address: map['address']?.toString() ?? '',
      date: map['date'] ?? 0,
      snippet: map['snippet']?.toString() ?? '',
    );
  }

  /// Returns formatted date as DateTime
  DateTime get dateTime => DateTime.fromMillisecondsSinceEpoch(date);
}

/// Exception class for SMS getter errors
class SmsGetterException implements Exception {
  final String message;

  SmsGetterException(this.message);

  @override
  String toString() => 'SmsGetterException: $message';
}

