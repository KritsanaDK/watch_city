// File: `lib/screens/last_report_screen.dart`
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../model/history_mode.dart';
import '../utils/secure_storage_keys.dart';
import '../utils/secure_storage_util.dart';
import '../widgets/app_bar.dart';
import '../widgets/google_maps.dart';
import '../widgets/report_list_item.dart';
import '../widgets/text/build_log.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? _userProfile;

  // ---------------- Load profile ----------------
  Future<void> _loadProfile() async {
    final profile = await SecureStorageUtil.readObject(
      SecureStorageKeys.userProfile,
    );

    if (!mounted) return;

    setState(() {
      _userProfile = profile;
    });
  }

  initState() {
    super.initState();
    _loadProfile();
    _initFCMListener();
  }

  void _initFCMListener() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Foreground: ${message.notification?.title}');
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomAppBar(),

            // Map
            Expanded(
              child: Stack(
                children: [
                  GoogleMaps(
                    mode: "new",
                    statuses: "reported,in_progress,completed",
                  ),
                  Column(
                    children: [
                      SizedBox(height: 5),
                      ReportListItem(mode: HistoryMode.in_progress),
                      SizedBox(height: 5),
                      ReportListItem(mode: HistoryMode.reported),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
