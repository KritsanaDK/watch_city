import 'package:watch_city/constants/colors.dart';
import 'package:watch_city/providers/api_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'navigation_screen.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  int notificationCount = 10;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var appState = context.watch<AppState>();
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(50),
        child: AppBar(
          backgroundColor: kWhiteColor,
          foregroundColor: kWhiteColor,
          toolbarHeight: 50.0,
          leading: Container(
            margin: const EdgeInsets.only(left: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12, // shadow color
                  blurRadius: 1, // how soft the shadow is
                  spreadRadius: 1, // how big the shadow is
                  offset: Offset(0, 1), // shadow position
                ),
              ],
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Center(child: Icon(Icons.arrow_back_ios_new, size: 16)),
              color: Colors.black,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          title: Align(
            alignment: Alignment.centerLeft,
            child: const Text(
              "แจ้งเตือน",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: Color(0xff071437),
                letterSpacing: 0.4,
              ),
            ),
          ),
          elevation: 0,
          actions: [],
        ),
      ),
      body: SafeArea(
        child: Container(
          color: kWhiteColor,
          child: notificationCount == 0
              ? Center(
                  child: Text(
                    "ไม่มีการแจ้งเตือน",
                    style: TextStyle(fontSize: 16, color: Color(0xff9CA3AF)),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  itemCount: notificationCount,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 6.0,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.white, width: 1),
                        borderRadius: BorderRadius.circular(8.0),
                        boxShadow: [
                          BoxShadow(
                            color: Color(
                              0xff35385A1A,
                            ).withOpacity(0.1), // shadow color
                            blurRadius: 6.7, // how soft the shadow is
                            spreadRadius: 0, // how big the shadow is
                            offset: Offset(0, 0), // shadow position
                          ),
                        ],
                      ),
                      child: InkWell(
                        onTap: () async {
                          appState.issueReport = true;

                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) =>
                                  NavigationScreen(currentPageIndex: 1),
                            ),
                          );
                        },
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: index % 2 == 0
                                ? kRedColor
                                : kYellowColor,
                            // light green background
                            radius: 18,
                            child: const Icon(
                              Icons.local_fire_department_outlined,
                              color: kWhiteColor,
                              size: 20,
                            ),
                          ),
                          trailing: Icon(
                            index % 2 == 0
                                ? Icons.info_outline
                                : Icons.access_time,
                            color: index % 2 == 0 ? kRedColor : kYellowColor,
                            size: 30,
                          ),
                          title: Text(
                            "แจ้งเหตุพบจุดความร้อนในพื้นที่ ${index + 1}",
                          ),
                          subtitle: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "ผู้แจ้ง: สมใจ ใจดี",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Text(
                                "วันที่ เวลาที่แจ้ง: 10/10/2568 15.05 น.",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Text(
                                "ต.แม่แตง ห่างจากคุณ ประมาณ 3.5 กม.",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                          // optional: subtle divider between tiles
                          dense: false,
                          minLeadingWidth: 0,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 6.0,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
