import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:watch_city/providers/api_service.dart';
import 'package:watch_city/screens/navigation_screen.dart';
import 'package:watch_city/screens/register/login_screen.dart';
import 'package:watch_city/services/fcm_service.dart';
import 'package:watch_city/utils/secure_storage_keys.dart';
import 'package:watch_city/utils/secure_storage_util.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await dotenv.load(fileName: 'assets/env/.env.debug');

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AppState())],
      child: const MyApp(),
    ),
  );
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
    super.initState();
    _loadAppState();
    FCMService().init(context);
  }

  _loadAppState() async {
    final token = await SecureStorageUtil.readString(
      SecureStorageKeys.firebase,
    );

    if (token != null && token.isNotEmpty) {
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
      home: goto,
    );
  }
}
