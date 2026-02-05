import 'package:flutter/foundation.dart';
import 'package:watch_city/widgets/alert/success_alert.dart';
import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../providers/api_service.dart';
import '../../utils/secure_storage_keys.dart';
import '../../utils/secure_storage_util.dart';
import '../../widgets/alert/dangerous_alert.dart';
import '../../widgets/button/circle_back_button.dart';
import '../../widgets/button/rounded_elevated_button.dart';
import '../../widgets/text/label_with_asterisk.dart';
import '../../widgets/text/rounded_text_field.dart';
import '../../widgets/text/section_title.dart';

class StaffInfoScreen extends StatefulWidget {
  const StaffInfoScreen({
    super.key,
    required this.organization,
    required this.positionName,
  });

  final String organization;
  final String positionName;

  @override
  State<StaffInfoScreen> createState() => _StaffInfoScreenState();
}

class _StaffInfoScreenState extends State<StaffInfoScreen> {
  final _formKey = GlobalKey<FormState>();

  late final _organizationController = TextEditingController(
    text: widget.organization,
  );
  late final _positionNameController = TextEditingController(
    text: widget.positionName,
  );

  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
    _organizationController.addListener(_onFieldChanged);
    _positionNameController.addListener(_onFieldChanged);
  }

  // ---------------- Validation ----------------
  void _onFieldChanged() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (valid != _isFormValid && mounted) {
      setState(() => _isFormValid = valid);
    }
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final positionName = _positionNameController.text;
    final organization = _organizationController.text;

    try {
      final body = {
        "organization": organization,
        "positionName": positionName,
        "status": "active",
      };

      print(body);

      final resp = await ApiService.officerProfile(body);
      print(resp);

      if (resp?['data']?['status'] == 200) {
        await SuccessAlert.show(
          context,
          title: 'บันทึกสำเร็จ',
          desc: '',
          autoDismissSeconds: 3,
        );

        if (mounted) {
          Navigator.of(context).pop();
        }
      }
    } catch (e) {
      final raw = e.toString();

      print(raw);
      final match = RegExp(r'"message":"(.*?)"').firstMatch(raw);
      final message = match?.group(1) ?? 'เกิดข้อผิดพลาด';

      await DangerousAlert.show(
        context,
        title: message,
        confirmText: 'กลับสู่หน้าหลัก',
      );
    }
  }

  @override
  void dispose() {
    _organizationController.dispose();
    _positionNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ข้อมูลสำหรับเจ้าหน้าที่',
          style: TextStyle(color: Colors.black),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle(text: 'กรอกข้อมูลสำหรับเจ้าหน้าที่'),
                const SizedBox(height: 16),
                const LabelWithAsterisk(text: 'สังกัด', showAsterisk: false),
                const SizedBox(height: 16),
                RoundedTextField(
                  controller: _organizationController,
                  obscureText: false,
                  hintText: 'กรุณากรอกสังกัดของท่าน',

                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'กรุณากรอกสังกัดของท่าน';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 20),
                const LabelWithAsterisk(text: 'ตำแหน่ง', showAsterisk: false),
                const SizedBox(height: 16),
                RoundedTextField(
                  controller: _positionNameController,
                  obscureText: false,
                  hintText: 'กรุณากรอกสังกัดของท่าน',

                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'กรุณากรอกสังกัดของท่าน';
                    }

                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),

      // ---------- Bottom Button ----------
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: RoundedElevatedButton(
            label: 'บันทึก',
            onPressed: _onSubmit,
            backgroundColor: kGreenColor,
            textColor: Colors.white,
          ),
        ),
      ),
    );
  }
}
