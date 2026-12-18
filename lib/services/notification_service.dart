import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/app_navigator.dart';
import '../core/formatters.dart';
import '../models/booking.dart';
import '../screens/my_bookings_screen.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const _payload = 'open_my_bookings';
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  Future<void> init() async {
    if (!_supported) return;
    try {
      const darwin = DarwinInitializationSettings();
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: darwin,
          macOS: darwin,
        ),
        onDidReceiveNotificationResponse: (r) => _open(r.payload),
      );

      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      _ready = true;

      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        final payload = launch!.notificationResponse?.payload;
        WidgetsBinding.instance.addPostFrameCallback((_) => _open(payload));
      }
    } catch (e) {
      debugPrint('Notification init failed: $e');
    }
  }
  Future<void> saveBookingNotification(Booking b) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(b.userId)
          .collection('notifications')
          .add({
        'title': 'Booking Confirmed',
        'body':
        '${b.carName} • ${fmtRange(b.pickUpDate, b.returnDate)} • ${fmtMoney(b.totalPrice)}',
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
        'bookingId': b.id,
      });
    } catch (e) {
      debugPrint('Save notification failed: $e');
    }
  }

  Future<void> showBookingConfirmed(Booking b) async {
    if (!_ready) return;
    try {
      await _plugin.show(
        (b.id ?? b.carId).hashCode & 0x7fffffff,
        'Booking Confirmed',

            '${b.carName} • ${fmtRange(b.pickUpDate, b.returnDate)} • ${fmtMoney(b.totalPrice)}',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'bookings',
            'Bookings',
            channelDescription: 'Booking confirmations',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
          macOS: DarwinNotificationDetails(),
        ),
        payload: _payload,
      );
    } catch (e) {
      debugPrint('Show notification failed: $e');
    }
  }

  Future<void> saveBookingCancelledNotification(Booking b) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(b.userId)
          .collection('notifications')
          .add({
        'title': 'Booking Cancelled',
        'body':
        '${b.carName} • ${fmtRange(b.pickUpDate, b.returnDate)} • Your booking has been cancelled.',
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
        'bookingId': b.id,
      });
    } catch (e) {
      debugPrint('Save cancellation notification failed: $e');
    }
  }

  Future<void> showBookingCancelled(Booking b) async {
    if (!_ready) return;

    try {
      await _plugin.show(
        ('cancelled_${b.id ?? b.carId}').hashCode & 0x7fffffff,
        'Booking Cancelled',
        '${b.carName} • Your booking has been cancelled.',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'bookings',
            'Bookings',
            channelDescription: 'Booking notifications',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
          macOS: DarwinNotificationDetails(),
        ),
        payload: _payload,
      );
    } catch (e) {
      debugPrint('Show cancellation notification failed: $e');
    }
  }

  void _open(String? payload) {
    if (payload != _payload) return;
    final nav = navigatorKey.currentState;
    if (nav == null) return;
    nav.popUntil((r) => r.isFirst);
    nav.push(MaterialPageRoute(builder: (_) => const MyBookingsScreen()));
  }
}
