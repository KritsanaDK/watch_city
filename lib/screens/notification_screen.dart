import 'package:watch_city/constants/colors.dart';
import 'package:watch_city/providers/api_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/notification_log.dart';
import '../providers/lib.dart';
import '../services/notification_log_service.dart';
import 'navigation_screen.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  int notificationCount = 10;

  List<NotificationLog> _logs = [];
  bool _loading = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _load();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  Future<void> _load() async {
    final result = await NotificationLogService.load();
    setState(() {
      _logs = result.reversed.toList(); // ใหม่สุดอยู่บน
      _loading = false;
    });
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
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
          ],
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
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _logs.isEmpty
          ? const Center(child: Text('ไม่มีประวัติแจ้งเตือน'))
          : SafeArea(
              child: ListView.builder(
                itemCount: _logs.length,
                itemBuilder: (context, index) {
                  final log = _logs[index];
                  return Container(
                    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 12),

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
                        index % 2 == 0 ? Icons.info_outline : Icons.access_time,
                        color: index % 2 == 0 ? kRedColor : kYellowColor,
                        size: 30,
                      ),
                      title: Text("${log.title}"),
                      subtitle: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "ผู้แจ้ง: ${log.body}",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Text(
                            "วันที่ เวลาที่แจ้ง: ${formatThaiDate(log.time.toString())} น.",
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
                  );
                },
              ),
            ),
    );
  }

  void _openDetail(NotificationLog log) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(log.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(log.body),
              const SizedBox(height: 12),
              Text(
                'Time: ${log.time}',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.grey),
              ),
              const SizedBox(height: 12),
              if (log.data.isNotEmpty) ...[
                const Text('Payload'),
                const SizedBox(height: 6),
                Text(log.data.toString()),
              ],
            ],
          ),
        );
      },
    );
  }
}
