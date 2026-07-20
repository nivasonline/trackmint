import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import 'parser_service.dart';

typedef OnTransactionDetected = void Function(ParsedTransaction parsed);

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) async {
  final payload = response.payload;
  if (payload != null && payload.isNotEmpty) {
    final parsed = ParserService.parse(payload);
    if (parsed != null) {
      NotificationService.onTransactionDetected?.call(parsed);
    }
  }
}

class NotificationService {
  static const MethodChannel _channel =
      MethodChannel("expensemind/notifications");

  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static OnTransactionDetected? onTransactionDetected;

  static void initialize({OnTransactionDetected? onDetected}) async {
    if (onDetected != null) {
      onTransactionDetected = onDetected;
    }

    try {
      await Permission.notification.request();
    } catch (_) {}

    // Initialize local notifications plugin
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    try {
      await _localNotificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _handleNotificationResponse,
        onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
      );
    } catch (_) {}

    // Check if app was opened by tapping a notification when closed/killed
    try {
      final initialData = await _channel.invokeMethod("getInitialNotification");
      if (initialData != null && initialData is Map) {
        final title = (initialData["title"] ?? "").toString();
        final text = (initialData["text"] ?? "").toString();
        final parsed = ParserService.parse(text, notificationTitle: title);
        if (parsed != null) {
          Future.delayed(const Duration(milliseconds: 600), () {
            onTransactionDetected?.call(parsed);
          });
        }
      }
    } catch (_) {}

    _channel.setMethodCallHandler((call) async {
      if (call.method != "notification") return;

      final data = Map<String, dynamic>.from(call.arguments);

      final title = data["title"] ?? "";
      final text = data["text"] ?? "";

      final parsed = ParserService.parse(text, notificationTitle: title);

      if (parsed == null) return;

      // Post system push notification alert
      await showTransactionAlertNotification(parsed, rawText: text);

      // Trigger active screen callback if app is currently open
      onTransactionDetected?.call(parsed);
    });
  }

  static Future<void> _handleNotificationResponse(
      NotificationResponse response) async {
    final payload = response.payload;
    if (payload != null && payload.isNotEmpty) {
      final parsed = ParserService.parse(payload);
      if (parsed != null) {
        // Tapping notification body -> open app & show confirmation sheet
        onTransactionDetected?.call(parsed);
      }
    }
  }

  static Future<void> showTransactionAlertNotification(
    ParsedTransaction parsed, {
    required String rawText,
  }) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'expensemind_alerts',
        'Transaction Alerts',
        channelDescription:
            'Notifications asking to confirm or discard detected transactions',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'Transaction Alert',
      );

      const notificationDetails = NotificationDetails(android: androidDetails);

      final actionType = parsed.isIncome ? "Credit" : "Expense";
      final amountStr = parsed.amount.toStringAsFixed(
          parsed.amount.truncateToDouble() == parsed.amount ? 0 : 2);

      final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      await _localNotificationsPlugin.show(
        notificationId,
        '💳 $actionType: ${parsed.title}',
        '₹$amountStr ${parsed.isIncome ? "received from" : "paid to"} ${parsed.title}. Tap to view & confirm.',
        notificationDetails,
        payload: rawText,
      );
    } catch (_) {}
  }

  static Future<void> showBudgetWarningNotification({
    required String title,
    required String body,
  }) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'expensemind_budget_warnings',
        'Budget Warning Alerts',
        channelDescription:
            'Notifications warning when monthly budget limit is exceeded',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'Budget Warning',
      );

      const notificationDetails = NotificationDetails(android: androidDetails);

      await _localNotificationsPlugin.show(
        888888, // Dedicated Notification ID for Budget Warning
        title,
        body,
        notificationDetails,
      );
    } catch (_) {}
  }

  static Future<void> openNotificationSettings() async {
    try {
      await _channel.invokeMethod("openNotificationSettings");
    } catch (e) {
      // ignore
    }
  }
}
