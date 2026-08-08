// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class NotificationService {
  NotificationService({
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
  }) : _messaging = messaging,
       _firestore = firestore;

  final FirebaseMessaging? _messaging;
  final FirebaseFirestore? _firestore;
  final StreamController<RemoteMessage> _messages =
      StreamController<RemoteMessage>.broadcast();
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;

  Stream<RemoteMessage> get messages => _messages.stream;

  Future<void> initialize() async {
    try {
      final FirebaseMessaging messaging =
          _messaging ?? FirebaseMessaging.instance;
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      _foregroundSubscription = FirebaseMessaging.onMessage.listen(
        _messages.add,
      );
      _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
        _messages.add,
      );
      final RemoteMessage? initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        _messages.add(initialMessage);
      }
    } catch (error, stackTrace) {
      developer.log(
        'FCM initialization unavailable on this platform.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> registerDeviceToken(String userId) async {
    try {
      final FirebaseMessaging messaging =
          _messaging ?? FirebaseMessaging.instance;
      final String? token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await _saveToken(userId, token);
      }
      await _tokenSubscription?.cancel();
      _tokenSubscription = messaging.onTokenRefresh.listen(
        (String refreshedToken) => _saveToken(userId, refreshedToken),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Unable to register the FCM device token.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> unregisterDeviceToken(String userId) async {
    final FirebaseMessaging messaging =
        _messaging ?? FirebaseMessaging.instance;
    final String? token = await messaging.getToken();
    if (token == null) {
      return;
    }
    await (_firestore ?? FirebaseFirestore.instance)
        .doc('users/$userId/notification_tokens/${_safeTokenId(token)}')
        .delete();
    await _tokenSubscription?.cancel();
    _tokenSubscription = null;
  }

  Future<void> dispose() async {
    await _tokenSubscription?.cancel();
    await _foregroundSubscription?.cancel();
    await _openedSubscription?.cancel();
    await _messages.close();
  }

  Future<void> _saveToken(String userId, String token) {
    return (_firestore ?? FirebaseFirestore.instance)
        .doc('users/$userId/notification_tokens/${_safeTokenId(token)}')
        .set(<String, Object?>{
          'token': token,
          'platform': defaultTargetPlatform.name,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  String _safeTokenId(String token) => Uri.encodeComponent(token);
}
