import 'package:flutter/material.dart';

import '../model/history_mode.dart';
import '../providers/api_service.dart';
import '../providers/lib.dart';
import '../utils/secure_storage_keys.dart';
import '../utils/secure_storage_util.dart';
import '../widgets/app_nav_button.dart';
import '../widgets/card/history_stat_card.dart';
import '../widgets/history_list_item.dart';
import '../widgets/text/section_title.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> incidents = [];
  List<Map<String, dynamic>> incidentsAll = [];
  Map<String, dynamic>? _userProfile;

  int limit = 5;
  int offset = 0;
  int total = 0;
  int totalPages = 1;
  int currentPage = 1;

  static const _pageTextStyle = TextStyle(
    fontSize: 19.5,
    fontWeight: FontWeight.w500,
  );

  // -------------------- API --------------------
  Future<void> _getIncidentsList({int page = 1}) async {
    final newOffset = (page - 1) * limit;

    String parameters =
        "?limit=${limit}&offset=${offset}&sortDirection=desc&filterOperator=eq";

    if (_userProfile!["role"] == "user") {
      parameters +=
          "&filterField=reporterUserId&filterValue=${_userProfile!["id"]}";
    }

    print(parameters);

    final result = await ApiService.getIncidentsList(parameters);

    final data = result?["data"]?["data"]?["incidents"];

    if (data is List) {
      setState(() {
        incidents = List<Map<String, dynamic>>.from(data);
        total = result?["data"]?["data"]?["pagination"]?["total"] ?? 0;
        limit = result?["data"]?["data"]?["pagination"]?["limit"] ?? limit;
        offset = newOffset;
        totalPages =
            result?["data"]?["data"]?["pagination"]?["totalPages"] ?? 1;
        currentPage = page;
      });
    } else {
      setState(() {
        incidents = [];
      });
    }
  }

  Future<void> _getIncidentsListAll({int page = 1}) async {
    final newOffset = (page - 1) * limit;

    print(_userProfile!["id"]);

    String parameters = "?sortDirection=desc&filterOperator=eq";

    if (_userProfile!["role"] == "user") {
      parameters +=
          "&filterField=reporterUserId&filterValue=${_userProfile!["id"]}";
    }

    final result = await ApiService.getIncidentsList(parameters);

    final data = result?["data"]?["data"]?["incidents"];

    if (data is List) {
      setState(() {
        incidentsAll = List<Map<String, dynamic>>.from(data);
      });
    } else {
      setState(() {
        incidentsAll = [];
      });
    }

    for (final e in incidentsAll) {
      print(e['status']);
    }
  }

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

  void _initializeData() async {
    await _loadProfile();
    await _getIncidentsList(page: 1);
    await _getIncidentsListAll(page: 1);
  }

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  // -------------------- UI --------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 8),
              const Center(child: Text('ประวัติ', style: _pageTextStyle)),
              const SizedBox(height: 16),

              // -------------------- STAT CARDS --------------------
              Row(
                children: [
                  Expanded(
                    child: HistoryStatCard(
                      count:
                          "${incidentsAll.where((e) => e["status"] == "reported").length}",
                      label: "จุดแจ้งเหตุ",
                      asset: "assets/images/mdi_fire-circle.png",
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: HistoryStatCard(
                      count:
                          "${incidentsAll.where((e) => e['status'].toString() == "in_progress").length}",
                      label: "กำลังดำเนินการ",
                      asset: "assets/images/mdi_fire-circle-yellow.png",
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: HistoryStatCard(
                      count:
                          "${incidentsAll.where((e) => e['status'].toString() == "completed").length}",
                      label: "เสร็จสิ้น",
                      asset: "assets/images/mdi_fire-circle-green.png",
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              const SectionTitle(text: 'รายการประวัติ'),
              const SizedBox(height: 8),

              // -------------------- LIST --------------------
              Expanded(
                child: incidents.isEmpty
                    ? const Center(child: Text('ไม่พบข้อมูล'))
                    : ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: incidents.length,
                        itemBuilder: (context, index) {
                          return HistoryListItem(
                            reporter:
                                '${incidents[index]['user'] == null ? '' : incidents[index]['user']['firstName'] + ' ' + incidents[index]['user']['lastName']}',
                            dateTime:
                                '${formatThaiDate(incidents[index]['createdAt'])}',
                            mode:
                                [
                                  HistoryMode.reported,
                                  HistoryMode.in_progress,
                                  HistoryMode.completed,
                                  HistoryMode.expired,
                                ].firstWhere(
                                  (e) =>
                                      e.titleEn == incidents[index]['status'],
                                  orElse: () => HistoryMode.expired,
                                ),
                            onTap: () {
                              // handle tap
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),

      // -------------------- PAGINATION --------------------
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // PREVIOUS
              AppNavButton(
                onPressed: currentPage > 1
                    ? () {
                        _getIncidentsList(page: currentPage - 1);
                      }
                    : () {},
                label: 'ก่อนหน้า',
                icon: Icons.arrow_back_ios,
                iconOnRight: false,
                color: currentPage > 1
                    ? const Color(0xff076A28)
                    : const Color(0xff9CA3AF),
              ),

              // PAGE TEXT
              Text("หน้า $currentPage จาก $totalPages", style: _pageTextStyle),

              // NEXT
              AppNavButton(
                onPressed: currentPage < totalPages
                    ? () {
                        _getIncidentsList(page: currentPage + 1);
                      }
                    : () {},
                label: 'ถัดไป',
                icon: Icons.arrow_forward_ios,
                iconOnRight: true,
                color: currentPage < totalPages
                    ? const Color(0xff076A28)
                    : const Color(0xff9CA3AF),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
