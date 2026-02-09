import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watch_city/constants/colors.dart';

import '../model/history_mode.dart';
import '../providers/api_service.dart';
import '../utils/secure_storage_keys.dart';
import '../utils/secure_storage_util.dart';
import '../widgets/app_bar.dart';
import '../widgets/category_switch_row.dart';
import '../widgets/google_maps.dart';
import '../widgets/report_list_item.dart';
import '../widgets/text/build_log.dart';
import '../widgets/text/label_with_asterisk.dart';

class InformationScreen extends StatefulWidget {
  const InformationScreen({super.key, this.issueReport = ""});

  final String issueReport;

  @override
  State<InformationScreen> createState() => _InformationScreenState();
}

class _InformationScreenState extends State<InformationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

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

  dynamic? _selectedCategoryId;

  List<dynamic> _categoriesLists = [];
  List<dynamic> _typeLists = [];

  /// ✅ UI state for switches
  final Map<String, bool> _typeActiveMap = {};

  bool get isCategorySelected => _selectedCategoryId != null;

  // ---------------- Load from API ----------------
  Future<void> _loadData() async {
    try {
      final categoryRes = await ApiService.getIncidentCategoriesLists();
      final typeRes = await ApiService.getIncidentTypeLists();

      if (!mounted) return;

      setState(() {
        _categoriesLists = categoryRes["data"]["data"]["categories"] ?? [];
      });

      setState(() {
        _typeLists = typeRes["data"]["data"]["types"] ?? [];
      });

      print(_typeLists);
    } catch (e) {
      debugPrint('Load data error: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppState>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(children: [_buildMainContent(), _buildBottomSheet()]),
    );
  }

  // ================= Main Content =================

  Widget _buildMainContent() {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomAppBar(),
          Expanded(
            child: Stack(
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.55,
                  child: GoogleMaps(
                    mode: "info",
                    categoryIds: _selectedCategoryId != null
                        ? _selectedCategoryId!["id"]
                        : null,
                    typeIds:
                        _typeActiveMap.entries
                                .where((e) => e.value == true)
                                .map((e) => e.key)
                                .join(',')
                                .toString() ==
                            ""
                        ? "-1"
                        : _typeActiveMap.entries
                              .where((e) => e.value == true)
                              .map((e) => e.key)
                              .join(',')
                              .toString(),
                    statuses: "reported,in_progress,completed",
                  ),
                ),
                _buildReportStatus(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportStatus() {
    return Column(
      children: const [
        SizedBox(height: 5),
        ReportListItem(mode: HistoryMode.in_progress),
        SizedBox(height: 5),
        ReportListItem(mode: HistoryMode.reported),
      ],
    );
  }

  // ================= Bottom Sheet =================

  Widget _buildBottomSheet() {
    return DraggableScrollableSheet(
      minChildSize: 0.25,
      maxChildSize: 0.25,
      initialChildSize: 0.25,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDragHandle(),
                  if (!isCategorySelected)
                    _buildCategoryDropdown()
                  else
                    _buildTypeSwitches(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDragHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: const BoxDecoration(
          color: Color(0xff076A28),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
    );
  }

  // ================= Dropdown =================

  Widget _buildCategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LabelWithAsterisk(text: 'เลือกหมวดหมู่', showAsterisk: true),
        const SizedBox(height: 16),
        DropdownButtonFormField<dynamic>(
          isExpanded: true,
          hint: const Text('เลือกหมวดหมู่'),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
          items: _categoriesLists
              .map(
                (c) => DropdownMenuItem<dynamic>(
                  value: c,
                  child: Text(c["categoryName"]),
                ),
              )
              .toList(),
          onChanged: (value) {
            setState(() {
              _selectedCategoryId = value;
            });

            _typeActiveMap.clear();
            for (final type in _typeLists.where(
              (e) => e["category"]["categoryKey"] == value["categoryKey"],
            )) {
              _typeActiveMap[type['id'].toString()] = type['isActive'] == true;
            }

            setState(() {});
          },
          validator: (value) => value == null ? 'กรุณาเลือกประเภทเหตุ' : null,
          decoration: _inputDecoration(),
        ),
      ],
    );
  }

  // ================= Switch List =================

  Widget _buildTypeSwitches() {
    return Column(
      children: [
        if (_selectedCategoryId != null) ...[
          Row(
            children: [
              InkWell(
                onTap: () async {
                  setState(() {
                    _selectedCategoryId = null;
                  });
                },
                child: Icon(Icons.arrow_back_ios),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _selectedCategoryId["categoryName"],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          if ([
            "user",
            "admin",
            "superadmin",
            "officer",
          ].contains(_userProfile!["role"])) ...[
            const SizedBox(height: 16),

            for (final type in _typeLists.where(
              (e) =>
                  e["category"]["categoryKey"] ==
                  _selectedCategoryId["categoryKey"],
            )) ...[
              CategorySwitchRow(
                assetPath: 'assets/images/circle-alert.png',
                label: type['typeName'],
                value: _typeActiveMap[type['id'].toString()] ?? false,
                onChanged: (value) {
                  setState(() {
                    _typeActiveMap[type['id'].toString()] = value;
                  });
                },
              ),
              Divider(color: kGrayLightColor),
            ],
          ],
        ],
      ],
    );
  }

  // ================= Decoration =================

  InputDecoration _inputDecoration() {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFDBDFE9)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFDBDFE9)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFDBDFE9)),
      ),
    );
  }
}
