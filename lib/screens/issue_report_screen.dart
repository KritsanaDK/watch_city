import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../constants/colors.dart';
import '../constants/style.dart';
import '../providers/api_service.dart';
import '../utils/secure_storage_keys.dart';
import '../utils/secure_storage_util.dart';
import '../widgets/alert/dangerous_alert.dart';
import '../widgets/alert/success_alert.dart';
import '../widgets/alert/warning_reason_alert.dart';
import '../widgets/button/circle_back_button.dart';
import '../widgets/button/rounded_elevated_button.dart';
import '../widgets/text/label_with_asterisk.dart';
import '../widgets/text/section_title.dart';

class IssueReportScreen extends StatefulWidget {
  const IssueReportScreen({
    super.key,
    required this.currentLatLng,
    required this.mode,
    this.incidentId,
  });

  final LatLng currentLatLng;
  final String mode;
  final String? incidentId;

  @override
  State<IssueReportScreen> createState() => _IssueReportScreenState();
}

class _IssueReportScreenState extends State<IssueReportScreen> {
  final _formKey = GlobalKey<FormState>();
  Map<String, dynamic>? _userProfile;

  String _locationString = "กำลังดึงพิกัด...";
  Map<String, dynamic>? dropdownCategory;
  Map<String, dynamic>? dropdownType;

  Map<String, dynamic> _incidentData = {};

  String? details;

  final _detailController = TextEditingController(
    text: !kDebugMode ? "" : "12345678",
  );

  final _resonController = TextEditingController(
    text: !kDebugMode ? "" : "12345678",
  );

  List<dynamic> _categoriesLists = [];
  List<dynamic> _typeLists = [];

  final ImagePicker _picker = ImagePicker();
  List<File> _images = [];
  List<String> _imagesStr = [];
  List<String> _imagesStrCopy = [];

  bool _isFormValid = false;

  // ===================== INIT =====================
  @override
  void initState() {
    super.initState();
    _loadProfileLocal();
    _loadProfile();
    _loadData();
  }

  @override
  void dispose() {
    _detailController.dispose();
    _resonController.dispose();
    super.dispose();
  }

  void _loadData() async {
    if (widget.mode == "new") {
      await _loadCategoriesLists();
      await _loadAddress();
    }

    if (widget.incidentId != null) {
      await _loadIncident();
    }
  }

  // ===================== FORM VALID =====================
  void _checkFormValid() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (_isFormValid != isValid) {
      setState(() => _isFormValid = isValid);
    }
  }

  // ===================== PERMISSION =====================
  Future<bool> _requestPermissions(ImageSource source) async {
    if (source == ImageSource.camera) {
      return await Permission.camera.request().isGranted;
    } else {
      return await Permission.photos.request().isGranted ||
          await Permission.storage.request().isGranted;
    }
  }

  // ===================== IMAGE PICK =====================
  Future<void> _pickImageFromSource(ImageSource source) async {
    if (_images.length >= 3) {
      _showSnack("สามารถอัพโหลดได้สูงสุด 3 รูป");
      return;
    }

    if (!await _requestPermissions(source)) {
      _showSnack("กรุณาอนุญาตการเข้าถึงรูปภาพหรือกล้อง");
      return;
    }

    // ================= CAMERA (ถ่ายทีละรูป) =================
    if (source == ImageSource.camera) {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (pickedFile != null && mounted) {
        setState(() {
          if (_images.length < 3) {
            _images.add(File(pickedFile.path));
          }
        });
      }
      return;
    }

    // ================= GALLERY (เลือกหลายรูป) =================
    final List<XFile> pickedFiles = await _picker.pickMultiImage(
      imageQuality: 80,
    );

    if (pickedFiles.isEmpty || !mounted) return;

    final remaining = 3 - _images.length;

    setState(() {
      _images.addAll(pickedFiles.take(remaining).map((e) => File(e.path)));
      _imagesStr.addAll(pickedFiles.take(remaining).map((e) => e.name));
    });

    if (pickedFiles.length > remaining) {
      _showSnack("เลือกได้สูงสุด 3 รูป");
    }
  }

  void _pickImage() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                const Text(
                  "ท่านต้องการถ่ายรูปหรือเลือกรูป",
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),

                _buildImageButton(
                  label: "ถ่ายรูป",
                  icon: Icons.camera_alt,
                  color: const Color(0xff076A28),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImageFromSource(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 10),

                _buildImageButton(
                  label: "เลือกรูปจากแกลเลอรี่",
                  asset: "assets/images/lucide-icon-photo.png",
                  outlined: true,
                  onTap: () {
                    Navigator.pop(context);
                    _pickImageFromSource(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ===================== ADDRESS =====================
  Future<void> _loadAddress() async {
    try {
      final placemarks = await placemarkFromCoordinates(
        widget.currentLatLng.latitude,
        widget.currentLatLng.longitude,
      );
      final p = placemarks.first;
      setState(() {
        _locationString =
            '${p.name}, ${p.subLocality}, ${p.locality}, ${p.administrativeArea}';
      });
    } catch (_) {
      setState(() => _locationString = "ไม่สามารถดึงพิกัดได้");
    }
  }

  // ===================== API =====================
  Future<void> _loadCategoriesLists() async {
    try {
      final categoryRes = await ApiService.getIncidentCategoriesLists();
      final typeRes = await ApiService.getIncidentTypeLists();

      if (!mounted) return;

      setState(() {
        _categoriesLists = categoryRes["data"]["data"]["categories"] ?? [];
        _typeLists = typeRes["data"]["data"]["types"] ?? [];
      });
    } catch (e) {
      debugPrint('Load categories/type failed: $e');
    }
  }

  Future<dynamic> _loadProfileLocal() async {
    final token = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );
    if (token == null) return;

    final me = await ApiService.me('better-auth.session_token=$token');

    if (!mounted || me == null) return;

    return me["data"]["data"];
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

  Future<void> _loadIncident() async {
    final resp = await ApiService.getIncidents(widget.incidentId!);

    if (!mounted || resp == null) return;

    final data = resp["data"]["data"];

    setState(() {
      _categoriesLists = [data["category"]];
      dropdownCategory = data["category"];

      _typeLists = [data["type"]];
      dropdownType = data["type"];
    });

    final List<File> files = [];

    if (data["images"] != null && data["images"].isNotEmpty) {
      for (final img in data["images"]) {
        try {
          final file = await ApiService.imageUrlToFile(img["url"]);
          files.add(file);

          _imagesStr.add(img["filename"]);
          _imagesStrCopy.add(img["filename"]);
        } catch (e) {
          debugPrint('Load image failed: $e');
        }
      }
    }

    if (!mounted) return;

    // -------- setState ครั้งเดียว --------
    setState(() {
      _incidentData = data;

      dropdownCategory = _categoriesLists
          .where((e) => e["id"] == data["categoryId"])
          .cast<Map<String, dynamic>>()
          .firstOrNull;

      dropdownType = _typeLists
          .cast<Map>()
          .where((e) => e["id"] == data["typeId"])
          .cast<Map<String, dynamic>>()
          .firstOrNull;

      _detailController.text = data["description"] ?? '';
      _images = files;
      _locationString = data["locationText"] ?? '';
    });

    // -------- post frame --------
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _checkFormValid();
      }
    });
  }

  // ===================== UI =====================
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final validCategory =
        _categoriesLists.any((e) => e["id"] == dropdownCategory?["id"])
        ? dropdownCategory
        : null;

    var filteredTypes = _typeLists;
    if (validCategory == null) {
      filteredTypes = <Map<String, dynamic>>[];
    } else {
      if (widget.incidentId == null) {
        filteredTypes = _typeLists
            .where(
              (e) =>
                  e["category"]["categoryKey"] == validCategory["categoryKey"],
            )
            .toList();
      }
    }

    final validType = filteredTypes.any((e) => e["id"] == dropdownType?["id"])
        ? dropdownType
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text('รายงานเหตุ', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CircleBackButton(),
      ),
      body: SafeArea(
        child: IgnorePointer(
          ignoring: widget.incidentId == null ? false : true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Form(
              key: _formKey,
              onChanged: _checkFormValid,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionTitle(text: 'พิกัด/ตำแหน่ง'),
                    const SizedBox(height: 8),
                    Text(_locationString),

                    const SizedBox(height: 20),
                    const SectionTitle(text: 'รายงานเหตุ'),

                    const SizedBox(height: 10),
                    const LabelWithAsterisk(
                      text: 'เลือกหมวดหมู่',
                      showAsterisk: true,
                    ),
                    const SizedBox(height: 8),

                    DropdownButtonFormField<Map<String, dynamic>>(
                      value: validCategory,
                      hint: const Text('เลือกหมวดหมู่'),
                      items: _categoriesLists
                          .map(
                            (e) => DropdownMenuItem<Map<String, dynamic>>(
                              value: e,
                              child: Text(e["categoryName"]),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          dropdownCategory = val;
                          dropdownType = null;
                        });
                      },
                      validator: (v) =>
                          v == null ? 'กรุณาเลือกหมวดหมู่เหตุ' : null,
                      decoration: _inputDecoration(),
                    ),

                    const SizedBox(height: 10),
                    const LabelWithAsterisk(
                      text: 'เลือกประเภท',
                      showAsterisk: true,
                    ),
                    const SizedBox(height: 8),

                    DropdownButtonFormField<Map<String, dynamic>>(
                      value: validType,
                      hint: const Text('เลือกประเภท'),
                      items: dropdownCategory == null
                          ? []
                          : widget.incidentId == null
                          ? _typeLists
                                .where(
                                  (e) =>
                                      e["category"]["categoryKey"] ==
                                      dropdownCategory!["categoryKey"],
                                )
                                .map(
                                  (e) => DropdownMenuItem<Map<String, dynamic>>(
                                    value: e,
                                    child: Text(e["typeName"]),
                                  ),
                                )
                                .toList()
                          : _typeLists
                                .toList()
                                .map(
                                  (e) => DropdownMenuItem<Map<String, dynamic>>(
                                    value: e,
                                    child: Text(e["typeName"]),
                                  ),
                                )
                                .toList(),
                      onChanged: (val) {
                        setState(() => dropdownType = val);
                      },
                      validator: (v) =>
                          v == null ? 'กรุณาเลือกประเภทเหตุ' : null,
                      decoration: _inputDecoration(),
                    ),

                    const SizedBox(height: 10),
                    const LabelWithAsterisk(
                      text: 'รายละเอียด',
                      showAsterisk: true,
                    ),
                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _detailController,
                      maxLines: 4,
                      onChanged: (v) => details = v,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'กรุณากรอกรายละเอียด' : null,
                      decoration: _inputDecoration(hint: 'กรอกรายละเอียด'),
                    ),

                    const SizedBox(height: 20),
                    _buildImageSection(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            if (_userProfile != null && widget.incidentId == null) ...[
              Expanded(
                child: RoundedElevatedButton(
                  backgroundColor: _isFormValid
                      ? kGreenColor
                      : const Color(0xffF3F4F6),
                  textColor: _isFormValid
                      ? Colors.white
                      : const Color(0xff9CA3AF),
                  label: widget.mode == 'new' ? "ส่งเรื่อง" : "บันทึก",
                  onPressed: _submit,
                ),
              ),
            ],
            if (_userProfile != null &&
                [
                  "admin",
                  "superadmin",
                  "officer",
                ].contains(_userProfile!["role"]) &&
                widget.incidentId != null) ...[
              Expanded(
                child: RoundedElevatedButton(
                  backgroundColor: _isFormValid
                      ? kGreenColor
                      : const Color(0xffF3F4F6),
                  textColor: _isFormValid
                      ? Colors.white
                      : const Color(0xff9CA3AF),
                  label: "รับเรื่อง",
                  onPressed: _recieve,
                ),
              ),
            ],

            if (widget.mode == 'info' &&
                [
                  "admin",
                  "superadmin",
                  "officer",
                ].contains(_userProfile?["role"]!)) ...[
              SizedBox(width: 20),
              Expanded(
                child: RoundedElevatedButton(
                  side: const BorderSide(color: Color(0xffE12819)),
                  backgroundColor: Colors.white,
                  textColor: const Color(0xffE12819),
                  label: "ยกเลิก",
                  onPressed: () async {
                    WarningReasonAlert.show(
                      context,
                      title: "ท่านต้องการยกเลิกใช่หรือไม่ ?",
                      onConfirm: (reason) async {
                        try {
                          final payload = {
                            "status": "cancelled",
                            "cancelledReason": reason,
                            "cancelledAt": DateTime.now().toUtc().toString(),
                          };

                          print(payload);

                          final resp = await ApiService.cancelIncidents(
                            widget.incidentId!,
                            payload,
                          );

                          print(resp);

                          await SuccessAlert.show(
                            context,
                            title: "สำเร็จ",
                            autoDismissSeconds: 2,
                          );

                          if (mounted) {
                            Navigator.of(context).pop();
                          }
                        } catch (e) {
                          DangerousAlert.show(
                            context,
                            title: "กรุณากรอกข้อมูลให้ครบถ้วน",
                            autoDismissSeconds: 2,
                          );
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ===================== SUBMIT =====================
  Future<void> _submit() async {
    if (!_isFormValid) {
      await DangerousAlert.show(
        context,
        title: 'กรุณากรอกข้อมูลให้ครบถ้วน',
        autoDismissSeconds: 2,
      );
      return;
    }

    try {
      dynamic profile = await _loadProfileLocal();
      Map<String, dynamic> payload = await buildPayload(profile);

      final resp = widget.incidentId == null
          ? await ApiService.incidentsBase64(payload)
          : await ApiService.updateIncidentsBase64(widget.incidentId!, payload);

      await SuccessAlert.show(
        context,
        title: "ส่งเรื่องเรียบร้อย",
        autoDismissSeconds: 2,
      );

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  // ===================== RECEIVE =====================
  Future<void> _recieve() async {
    if (!_isFormValid) {
      await DangerousAlert.show(
        context,
        title: 'กรุณากรอกข้อมูลให้ครบถ้วน',
        autoDismissSeconds: 2,
      );
      return;
    }

    try {
      dynamic profile = await _loadProfileLocal();
      Map<String, dynamic> payload = {
        "incidentId": widget.incidentId,
        "officerId": _incidentData["reporterUserId"].toString(),
        "assignedByUserId": profile["id"].toString(),
        "status": "assigned",
        "note": _detailController.text,
      };

      print(payload);

      final resp = ApiService.incidentAssignments(payload);

      await SuccessAlert.show(
        context,
        title: "ส่งเรื่องเรียบร้อย",
        autoDismissSeconds: 2,
      );

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      print(e);
    }
  }

  // -------------------- build payload --------------------
  Future<Map<String, dynamic>> buildPayload(Map profile) async {
    final List<Map<String, dynamic>> imagesBase64 = [];

    for (final entry in _images.asMap().entries) {
      final index = entry.key;
      final img = entry.value;

      final bytes = await img.readAsBytes();
      final base64Str = base64Encode(bytes);

      if (_imagesStrCopy.where((e) => e == _imagesStr[index]).isNotEmpty) {
        continue;
      }

      imagesBase64.add({
        "base64": base64Str,
        "filename": img.path.split('/').last,
        "mimeType": "image/jpeg",
      });
    }

    // 2️⃣ สร้าง payload
    final Map<String, dynamic> payload = {
      "reporterUserId": profile["id"],
      "categoryId": dropdownCategory!["id"],
      "typeId": dropdownType!["id"],
      "latitude": widget.currentLatLng.latitude,
      "longitude": widget.currentLatLng.longitude,
      "locationText": _locationString,
      "description": _detailController.text,
      "status": "reported",
      "cancelledReason": "",
      "imagesBase64": imagesBase64,
    };

    return payload;
  }

  // ===================== WIDGET HELPERS =====================
  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: border,
      enabledBorder: border,
      focusedBorder: border,
      errorBorder: border,
    );
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("อัพโหลดรูปภาพ (สูงสุด 3 รูป)"),
            Text("${_images.length}/3"),
          ],
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xffFFE8C8),
            foregroundColor: const Color(0xffFF9000),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: _pickImage,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset("assets/images/lucide-icon-photo.png"),
              const SizedBox(width: 2),
              const Text("อัพโหลดรูปภาพ"),
            ],
          ),
        ),
        if (_images.isNotEmpty) _buildImagePreview(),
      ],
    );
  }

  Widget _buildImagePreview() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _images.length,
        itemBuilder: (_, i) => Stack(
          children: [
            Container(
              margin: const EdgeInsets.only(right: 8),
              width: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: FileImage(_images[i]),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: () async {
                  try {
                    final resp = await ApiService.incidentDeleteImage(
                      _incidentData["images"][i]["id"],
                    );
                  } catch (e) {}

                  setState(() {
                    _images.removeAt(i);
                    _imagesStr.removeAt(i);
                  });
                },
                child: const CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.black54,
                  child: Icon(Icons.close, size: 14, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageButton({
    required String label,
    IconData? icon,
    String? asset,
    bool outlined = false,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: outlined ? Colors.white : color,
        foregroundColor: outlined ? const Color(0xffFF9000) : Colors.white,
        side: outlined ? const BorderSide(color: Color(0xffFF9000)) : null,
        minimumSize: const Size(double.infinity, 50),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) Icon(icon),
          if (asset != null) Image.asset(asset, height: 20),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
