import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:another_flushbar/flushbar.dart';
import 'package:srigunting_app/src/infrastructure/constant/notification_text.dart';
import 'package:srigunting_app/src/infrastructure/navigation/nav_key.dart';
import 'package:srigunting_app/src/infrastructure/theme/colors.dart';
import 'package:srigunting_app/src/routing/routing_constant.dart';
class FirebaseMessagingService{
  static final FirebaseMessagingService _instance=FirebaseMessagingService._internal();
  factory FirebaseMessagingService()=>_instance;
  FirebaseMessagingService._internal();
  FirebaseMessaging get _messaging=>FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications=FlutterLocalNotificationsPlugin();
  final StreamController<RemoteMessage> _foregroundMessageController=StreamController<RemoteMessage>.broadcast();
  Stream<RemoteMessage> get onForegroundMessage=>_foregroundMessageController.stream;
  @visibleForTesting
  void emitForegroundMessage(RemoteMessage message){_foregroundMessageController.add(message);}
  static const AndroidNotificationChannel _androidChannel=AndroidNotificationChannel('srigunting_notifications','Srigunting Notifications',description:'Main notification channel for Srigunting app',importance:Importance.max,playSound:true,enableVibration:true);
  Future<void> initialize() async{
    try{
      NotificationSettings settings=await _messaging.requestPermission(alert:true,announcement:false,badge:true,carPlay:false,criticalAlert:false,provisional:false,sound:true);
      if(kDebugMode){print('Firebase Messaging permission status: ${settings.authorizationStatus}');}
      try{await _messaging.setForegroundNotificationPresentationOptions(alert:true,badge:true,sound:true);}
      catch(e){if(kDebugMode){print('Error setting foreground presentation options: $e');}}
      try{await _initializeLocalNotifications();}
      catch(e){if(kDebugMode){print('Error initializing local notifications: $e');}}
      _setupMessageHandlers();
      String? token=await _messaging.getToken();
      if(kDebugMode){print('FCM Token: $token');}
    }catch(e){if(kDebugMode){print('Error initializing Firebase Messaging: $e');}}
  }
  Future<void> _initializeLocalNotifications() async{
    const androidSettings=AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings=DarwinInitializationSettings(requestAlertPermission:true,requestBadgePermission:true,requestSoundPermission:true);
    const initializationSettings=InitializationSettings(android:androidSettings,iOS:iosSettings);
    await _localNotifications.initialize(
      settings:initializationSettings,
      onDidReceiveNotificationResponse:(NotificationResponse details){
        if(details.payload!=null && details.payload!.isNotEmpty){
          try{
            final Map<String,dynamic> data=jsonDecode(details.payload!);
            String?route=data['route'];
            String?slug=data['slug'];
            _navigateToRoute(route??Routing.NOTIFICATION,slug);
          }catch(e){
            if(kDebugMode){print('Error parsing local notification payload: $e');}
            _navigateToRoute(Routing.NOTIFICATION,details.payload);
          }
        }else{_navigateToRoute(Routing.NOTIFICATION,null);}
      }
    );
    if(Platform.isAndroid){await _localNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(_androidChannel);}
  }
  void _setupMessageHandlers(){
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);
    _messaging.getInitialMessage().then((RemoteMessage? message){if(message!=null){_handleMessageOpenedApp(message);}});
  }
  void _handleForegroundMessage(RemoteMessage message){
    if(kDebugMode){
      print('Received foreground message: ${message.messageId}');
      print('Title: ${message.notification?.title}');
      print('Body: ${message.notification?.body}');
      print('Data: ${message.data}');
    }
    _foregroundMessageController.add(message);
    _showSystemTrayNotification(message);
    _showInAppNotification(message);
  }
  Future<void> _showSystemTrayNotification(RemoteMessage message) async{
    try{
      final title=localizeNotificationText(message.notification?.title??message.data['title']??'Notifikasi');
      final body=localizeNotificationText(message.notification?.body??message.data['body']??'');
      final payloadJson=jsonEncode(message.data);
      const androidDetails=AndroidNotificationDetails(
        'srigunting_notifications',
        'Srigunting Notifications',
        channelDescription:'Main notification channel for Srigunting app',
        importance:Importance.max,
        priority:Priority.max,
        playSound:true,
        enableVibration:true,
        icon:'@mipmap/ic_launcher',
        visibility:NotificationVisibility.public,
        audioAttributesUsage:AudioAttributesUsage.notification
      );
      const iosDetails=DarwinNotificationDetails(presentAlert:true,presentBadge:true,presentSound:true);
      const notificationDetails=NotificationDetails(android:androidDetails,iOS:iosDetails);
      await _localNotifications.show(id:DateTime.now().millisecondsSinceEpoch ~/ 1000,title:title,body:body,notificationDetails:notificationDetails,payload:payloadJson);
    }catch(e){if(kDebugMode){print('Error showing system tray notification: $e');}}
  }
  void _handleMessageOpenedApp(RemoteMessage message){
    if(kDebugMode){
      print('Message opened app: ${message.messageId}');
      print('Title: ${message.notification?.title}');
      print('Body: ${message.notification?.body}');
      print('Data: ${message.data}');
    }
    _handleNotificationNavigation(message);
  }
  void _showInAppNotification(RemoteMessage message){
    final context=NavigationService.instance.navigatorKey.currentContext;
    if(context!=null && context.mounted){
      Flushbar(
        title:localizeNotificationText(message.notification?.title??'Notifikasi'),
        message:localizeNotificationText(message.notification?.body??''),
        duration:const Duration(seconds:4),
        backgroundColor:AppColors.bgBasePrimary,
        titleColor:AppColors.textBasePrimary,
        messageColor:AppColors.textBaseSecondary,
        icon:const Icon(Icons.notifications,color:AppColors.iconBrandPrimary),
        margin:const EdgeInsets.all(16),
        borderRadius:BorderRadius.circular(8),
        flushbarPosition:FlushbarPosition.TOP,
        onTap:(flushbar){
          flushbar.dismiss();
          _handleNotificationNavigation(message);
        }
      ).show(context);
    }else{if(kDebugMode){print('Cannot show notification: context is null or not mounted');}}
  }
  void _handleNotificationNavigation(RemoteMessage message){
    final data=message.data;
    if(kDebugMode){print('Notification data received: $data');}
    String?route=data['route'];
    String?slug=data['slug'];
    if(route!=null && route.isNotEmpty){_navigateToRoute(route,slug);}
    else{_navigateToRoute(Routing.APP,null);}
    if(data.containsKey('action')){
      final action=data['action'];
      if(kDebugMode){print('Handle action: $action');}
    }
  }
  Future<void> _navigateToRoute(String route,String? slug) async{
    int retries=0;
    while(retries<15){
      final context=NavigationService.instance.navigatorKey.currentContext;
      if(context!=null && context.mounted){
        try{
          Map<String,String>? arguments;
          if(slug!=null && slug.isNotEmpty){arguments={'slug':slug};}
          if(kDebugMode){
            print('Navigating to route: $route (attempt: $retries)');
            if(arguments!=null){print('With arguments: $arguments');}
          }
          Navigator.pushNamed(context,route,arguments:arguments);
          return;
        }catch(e){
          if(kDebugMode){print('Error navigating to route $route: $e');}
          Navigator.pushNamedAndRemoveUntil(context,Routing.APP,(route)=>false);
          return;
        }
      }
      await Future.delayed(const Duration(milliseconds:200));
      retries++;
    }
    if(kDebugMode){print('Cannot navigate: context is null or not mounted after retries');}
  }
  Future<String?> getToken() async{
    try{
      if(kDebugMode){print('FirebaseMessagingService: Getting token...');}
      if(Platform.isIOS){
        String? apnsToken;
        int apnsRetries=0;
        while(apnsRetries<5 && (apnsToken==null || apnsToken.isEmpty)){
          apnsToken=await _messaging.getAPNSToken();
          if(apnsToken!=null && apnsToken.isNotEmpty){break;}
          await Future.delayed(const Duration(seconds:1));
          apnsRetries++;
        }
        if(kDebugMode){print('FirebaseMessagingService: APNs Token retrieved: ${apnsToken!=null?'Success':'Null'}');}
      }
      String?token=await _messaging.getToken();
      if(kDebugMode){print('FirebaseMessagingService: Token retrieved: ${token!=null?'Success':'Null'}');}
      if(token!=null){if(kDebugMode){print('FirebaseMessagingService: Token value: $token');}}
      return token;
    }catch(e){
      if(kDebugMode){
        print('FirebaseMessagingService: Error getting FCM token: $e');
        print('FirebaseMessagingService: Error details: ${e.toString()}');
      }
      return null;
    }
  }
  Future<void> subscribeToTopic(String topic) async{
    try{
      await _messaging.subscribeToTopic(topic);
      if(kDebugMode){print('Subscribed to topic: $topic');}
    }catch(e){if(kDebugMode){print('Error subscribing to topic $topic: $e');}}
  }
  Future<void> unsubscribeFromTopic(String topic) async{
    try{
      await _messaging.unsubscribeFromTopic(topic);
      if(kDebugMode){print('Unsubscribed from topic: $topic');}
    }catch(e){if(kDebugMode){print('Error unsubscribing from topic $topic: $e');}}
  }
  String getPlatform(){
    if(Platform.isAndroid){return 'android';}
    else if(Platform.isIOS){return 'ios';}
    return 'unknown';
  }
  Future<bool> isInitialized() async{
    try{
      if(kDebugMode){print('FirebaseMessagingService: Checking initialization...');}
      String?token=await _messaging.getToken();
      if(kDebugMode){print('FirebaseMessagingService: Token result: ${token!=null?"Success":"Null"}');}
      return token!=null;
    }catch(e){
      if(kDebugMode){print('FirebaseMessagingService: Initialization check failed: $e');}
      return false;
    }
  }
}
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async{
  if(kDebugMode){
    print('Handling background message: ${message.messageId}');
    print('Title: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
    print('Data: ${message.data}');
  }
  try{
    WidgetsFlutterBinding.ensureInitialized();
    final FlutterLocalNotificationsPlugin localNotifications=FlutterLocalNotificationsPlugin();
    const androidSettings=AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings=DarwinInitializationSettings();
    const initializationSettings=InitializationSettings(android:androidSettings,iOS:iosSettings);
    await localNotifications.initialize(settings:initializationSettings);

    if(Platform.isAndroid){
      await localNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(
        const AndroidNotificationChannel(
          'srigunting_notifications',
          'Srigunting Notifications',
          description:'Main notification channel for Srigunting app',
          importance:Importance.max,
          playSound:true,
          enableVibration:true,
        ),
      );
    }
    final title=localizeNotificationText(message.notification?.title??message.data['title']??'Notifikasi');
    final body=localizeNotificationText(message.notification?.body??message.data['body']??'');
    final payloadJson=jsonEncode(message.data);
    const androidDetails=AndroidNotificationDetails(
      'srigunting_notifications',
      'Srigunting Notifications',
      channelDescription:'Main notification channel for Srigunting app',
      importance:Importance.max,
      priority:Priority.max,
      playSound:true,
      enableVibration:true,
      icon:'@mipmap/ic_launcher',
      visibility:NotificationVisibility.public,
      audioAttributesUsage:AudioAttributesUsage.notification,
    );
    const iosDetails=DarwinNotificationDetails(presentAlert:true,presentBadge:true,presentSound:true);
    const notificationDetails=NotificationDetails(android:androidDetails,iOS:iosDetails);
    await localNotifications.show(
      id:DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title:title,
      body:body,
      notificationDetails:notificationDetails,
      payload:payloadJson,
    );
  }catch(e){if(kDebugMode){print('Error showing background notification: $e');}}
}
