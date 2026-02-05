import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:watch_city/providers/api_service.dart';
import 'package:watch_city/screens/navigation_screen.dart';
import 'package:watch_city/screens/register/login_screen.dart';
import 'package:watch_city/utils/secure_storage_keys.dart';
import 'package:watch_city/utils/secure_storage_util.dart';

import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<bool> requestLocationPermission() async {
  final status = await Permission.location.request();

  if (status.isGranted) {
    return true;
  }

  if (status.isPermanentlyDenied) {
    openAppSettings();
  }

  return false;
}

Future<void> checkLocationService() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    await Geolocator.openLocationSettings();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ENV = debug, staging, prod
  const env = String.fromEnvironment('ENV', defaultValue: 'debug');

  // env file inside assets
  final envFilePath = 'assets/env/.env.$env';

  await requestLocationPermission();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  try {
    await dotenv.load(fileName: envFilePath);
    print('Loaded $envFilePath');
  } catch (e) {
    print('Failed to load $envFilePath, fallback to assets/env/.env');

    await dotenv.load(fileName: 'assets/env/.env');
  }

  print('API_HOST: ${dotenv.env['API_HOST']}');

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AppState())],
      child: const MyApp(),
    ),
  );
}

Future<void> requestNotificationPermission() async {
  final messaging = FirebaseMessaging.instance;

  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  print(settings.authorizationStatus);
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Widget goto = LoginScreen();

  @override
  void initState() {
    // TODO: implement initState

    super.initState();
    _loadAppState();
    requestNotificationPermission();
  }

  _loadAppState() async {
    String? token = await SecureStorageUtil.readString(
      SecureStorageKeys.firebase,
    );

    if (token != "" && token != null) {
      setState(() {
        goto = NavigationScreen(currentPageIndex: 0);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        textTheme: GoogleFonts.notoSansThaiTextTheme(
          Theme.of(context).textTheme,
        ),
      ),
      home: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: goto,
      ),
    );
  }
}
