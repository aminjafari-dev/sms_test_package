# SMS Getter

A Flutter plugin to read SMS messages from Android devices. This plugin provides easy access to SMS data with proper permission handling and organized conversation views.

## Features

- ✅ Read all SMS messages
- ✅ Get SMS conversations with pagination
- ✅ Get messages for specific conversations
- ✅ Get messages from specific phone numbers
- ✅ Proper permission handling
- ✅ Type-safe Dart models
- ✅ Android only (iOS not supported due to platform restrictions)

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  sms_getter: ^1.0.0
```

## Permissions

This plugin requires the `READ_SMS` permission on Android. The permission is automatically requested when needed.

Add this to your `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.READ_SMS" />
```

## Usage

### Import the package

```dart
import 'package:sms_getter/sms_getter.dart';
```

### Check and request permissions

```dart
// Check if permission is already granted
bool hasPermission = await SmsGetter.checkPermission();

// Request permission if not granted
bool granted = await SmsGetter.requestPermission();
```

### Get all SMS messages

```dart
try {
  List<SmsMessage> messages = await SmsGetter.getAllSms();
  for (SmsMessage message in messages) {
    print('From: ${message.address}');
    print('Body: ${message.body}');
    print('Date: ${message.dateTime}');
    print('Type: ${message.isIncoming ? "Incoming" : "Outgoing"}');
  }
} catch (e) {
  print('Error: $e');
}
```

### Get conversations

```dart
try {
  // Get first 20 conversations
  List<SmsConversation> conversations = await SmsGetter.getConversations(
    limit: 20,
    offset: 0,
  );
  
  for (SmsConversation conversation in conversations) {
    print('Thread ID: ${conversation.threadId}');
    print('Address: ${conversation.address}');
    print('Latest message: ${conversation.snippet}');
    print('Date: ${conversation.dateTime}');
  }
} catch (e) {
  print('Error: $e');
}
```

### Get messages for a specific conversation

```dart
try {
  List<SmsMessage> messages = await SmsGetter.getConversationMessages('123');
  // Process messages...
} catch (e) {
  print('Error: $e');
}
```

### Get messages from a specific phone number

```dart
try {
  List<SmsMessage> messages = await SmsGetter.getMessagesByAddress('+1234567890');
  // Process messages...
} catch (e) {
  print('Error: $e');
}
```

## Data Models

### SmsMessage

Represents a single SMS message with the following properties:

```dart
class SmsMessage {
  final String id;           // Unique message ID
  final String address;      // Phone number or address
  final String body;         // Message content
  final int date;           // Message timestamp (milliseconds)
  final int dateSent;       // Sent timestamp (milliseconds)
  final int type;           // Message type (1=incoming, 2=outgoing)
  final int read;           // Read status (0=unread, 1=read)
  final int? threadId;      // Conversation thread ID
  
  // Helper properties
  bool get isIncoming;      // True if incoming message
  bool get isOutgoing;      // True if outgoing message
  bool get isRead;          // True if message is read
  DateTime get dateTime;    // Date as DateTime object
}
```

### SmsConversation

Represents an SMS conversation thread:

```dart
class SmsConversation {
  final int id;             // Conversation ID
  final int threadId;       // Thread ID for getting messages
  final String address;     // Phone number or address
  final int date;          // Last message timestamp
  final String snippet;     // Preview of latest message
  
  // Helper properties
  DateTime get dateTime;    // Date as DateTime object
}
```

## Error Handling

The plugin throws `SmsGetterException` for various error conditions:

```dart
try {
  List<SmsMessage> messages = await SmsGetter.getAllSms();
} on SmsGetterException catch (e) {
  print('SMS Getter Error: ${e.message}');
} catch (e) {
  print('General Error: $e');
}
```

## Example App

Check the `example/` directory for a complete example app demonstrating all features of the plugin.

## Platform Support

- ✅ Android (API level 16+)
- ❌ iOS (not supported due to platform restrictions)

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Changelog

### 1.0.0
- Initial release
- Support for reading SMS messages
- Support for conversation views
- Permission handling
- Type-safe models