// File: lib/screens/navigation_screen.dart
import 'package:watch_city/constants/colors.dart';
import 'package:watch_city/screens/profile_screen.dart';
import 'package:flutter/material.dart';

import 'history_screen.dart';
import 'home_screen.dart';
import 'information_screen.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key, this.currentPageIndex = 0});

  final int currentPageIndex;

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  NavigationDestinationLabelBehavior labelBehavior =
      NavigationDestinationLabelBehavior.alwaysShow;

  late int _currentPageIndex;

  final List<Widget> pages = [
    HomeScreen(),
    InformationScreen(),
    HistoryScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentPageIndex = widget.currentPageIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: kOrangeColor);
            }
            return const IconThemeData(color: Colors.black54);
          }),
          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(color: kOrangeColor);
            }
            return const TextStyle(color: Colors.black54);
          }),
          indicatorColor: Colors.transparent,
          backgroundColor: Colors.white,
        ),
        child: NavigationBar(
          backgroundColor: Colors.white,
          labelBehavior: labelBehavior,
          selectedIndex: _currentPageIndex,
          onDestinationSelected: (int index) {
            setState(() {
              _currentPageIndex = index;
            });
          },
          destinations: <Widget>[
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'หน้าแรก',
            ),
            NavigationDestination(
              icon: Icon(Icons.layers),
              label: 'ชั้นข้อมูล',
            ),
            NavigationDestination(icon: Icon(Icons.history), label: 'ประวัติ'),
            NavigationDestination(icon: Icon(Icons.person), label: 'โปรไฟล์'),
          ],
        ),
      ),
      body: pages[_currentPageIndex],
    );
  }
}
