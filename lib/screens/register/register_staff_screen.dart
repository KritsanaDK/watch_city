import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:watch_city/screens/register/register_security_screen.dart';

import '../../constants/colors.dart';
import '../../providers/api_service.dart';
import '../../widgets/alert/dangerous_alert.dart';
import '../../widgets/button/circle_back_button.dart';
import '../../widgets/button/rounded_elevated_button.dart';
import '../../widgets/google_maps.dart';
import '../../widgets/text/section_title.dart';
import '../../widgets/text/text_input.dart';

class RegisterStaffScreen extends StatefulWidget {
  const RegisterStaffScreen({
    super.key,
    required this.mode,
    required this.isStaff,
    required this.payload,
  });

  final String mode;
  final bool isStaff;
  final Map<String, dynamic> payload;

  @override
  State<RegisterStaffScreen> createState() => _RegisterStaffScreenState();
}

class _RegisterStaffScreenState extends State<RegisterStaffScreen> {
  final _formKey = GlobalKey<FormState>();

  // ---------------- Controllers ----------------
  final _staffCode = TextEditingController(
    text: !kDebugMode ? "" : "officer_local_69",
  );
  final _positionName = TextEditingController(text: !kDebugMode ? "" : "xxxx");
  final _organization = TextEditingController(text: !kDebugMode ? "" : "xxxx");
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();

  // ---------------- State ----------------
  bool _isLoading = false;

  // ---------------- Getter ----------------
  bool get isEditMode => widget.mode == 'edit';

  bool get isFormValid =>
      _formKey.currentState?.validate() == true &&
      _latitude.text.isNotEmpty &&
      _longitude.text.isNotEmpty;

  // ---------------- Lifecycle ----------------
  @override
  void dispose() {
    _staffCode.dispose();
    _positionName.dispose();
    _organization.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  // ---------------- Validators ----------------
  String? _required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? 'กรุณากรอก$label' : null;

  // ---------------- Submit ----------------
  Future<void> _onSubmit() async {
    if (!isFormValid) {
      await DangerousAlert.show(
        context,
        title: 'ข้อมูลไม่ครบถ้วน',
        desc: 'กรุณากรอกข้อมูลและเลือกตำแหน่งบนแผนที่',
      );
      return;
    }

    setState(() => _isLoading = true);

    final payload = {
      ...widget.payload,
      'mode': widget.mode,
      'staffCode': _staffCode.text.trim(),
      'officer': {
        'organization': _organization.text.trim(),
        'positionName': _positionName.text.trim(),
        'workingLat': double.parse(_latitude.text),
        'workingLong': double.parse(_longitude.text),
        "status": "active",
      },
    };

    print(payload);

    if (widget.isStaff) {
      setState(() => _isLoading = false);

      try {
        final result = await ApiService.secretCodeVerify(_staffCode.text);

        print(result);

        // if (result["data"]["status"] != 200) {}
      } catch (e) {
        await DangerousAlert.show(
          context,
          title: 'ผิดพลาด',
          desc: 'ไม่สามารถดำเนินการได้\nกรุณาลองใหม่อีกครั้ง',
        );
        return;
      }
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterSecurityScreen(
          mode: widget.mode,
          isStaff: widget.isStaff,
          payload: payload,
        ),
      ),
    );
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditMode ? 'แก้ไขข้อมูลส่วนตัว' : 'ลงทะเบียน',
          style: const TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CircleBackButton(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onChanged: () => setState(() {}),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle(text: 'ข้อมูลเจ้าหน้าที่'),
                const SizedBox(height: 20),

                TextInput(
                  controller: _staffCode,
                  inputTextTitle: 'รหัสเจ้าหน้าที่',
                  inputHint: 'กรุณากรอกรหัสเจ้าหน้าที่',
                  validator: (v) => _required(v, 'รหัสเจ้าหน้าที่'),
                ),
                TextInput(
                  controller: _organization,
                  inputTextTitle: 'หน่วยงาน/สังกัด',
                  inputHint: 'กรุณากรอกชื่อหน่วยงาน',
                  validator: (v) => _required(v, 'หน่วยงาน/สังกัด'),
                ),
                TextInput(
                  controller: _positionName,
                  inputTextTitle: 'ตำแหน่ง',
                  inputHint: 'กรุณากรอกชื่อตำแหน่ง',
                  showAsterisk: false,
                ),

                const Divider(height: 40),

                _buildLocationSection(),

                const SizedBox(height: 30),

                RoundedElevatedButton(
                  label: isEditMode ? 'บันทึก' : 'ต่อไป',
                  isLoading: _isLoading,
                  backgroundColor: isFormValid ? kOrangeColor : kGrayLightColor,
                  textColor: kWhiteColor,
                  onPressed: _isLoading ? null : _onSubmit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- Location Section ----------------
  Widget _buildLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ตำแหน่งหน่วยงาน (คลิกบนแผนที่)',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: GoogleMaps(
            mode: 'staff',
            onLocationSelected: (latLng) {
              setState(() {
                _latitude.text = latLng.latitude.toString();
                _longitude.text = latLng.longitude.toString();
              });
            },
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _readonlyCoordinateField('LATITUDE', _latitude),
            const SizedBox(width: 12),
            _readonlyCoordinateField('LONGITUDE', _longitude),
          ],
        ),
      ],
    );
  }

  Widget _readonlyCoordinateField(
    String label,
    TextEditingController controller,
  ) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 16,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            readOnly: true,
            controller: controller,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 8,
                horizontal: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
