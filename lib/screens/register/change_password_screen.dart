import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:watch_city/widgets/alert/success_alert.dart';

import '../../constants/colors.dart';
import '../../providers/api_service.dart';
import '../../widgets/alert/dangerous_alert.dart';
import '../../widgets/button/circle_back_button.dart';
import '../../widgets/button/rounded_elevated_button.dart';
import '../../widgets/text/label_with_asterisk.dart';
import '../../widgets/text/rounded_text_field.dart';
import '../../widgets/text/section_title.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _passwordOldController = TextEditingController(
    text: kDebugMode ? '' : '',
  );
  final _passwordController = TextEditingController(text: kDebugMode ? '' : '');
  final _passwordConfirmController = TextEditingController(
    text: kDebugMode ? '' : '',
  );

  bool _isLoading = false;

  bool get _canSubmit => !_isLoading;

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isLoading) return;

    setState(() => _isLoading = true);

    final body = {
      'currentPassword': _passwordOldController.text,
      'newPassword': _passwordController.text,
      'revokeOtherSessions': false,
    };

    try {
      final resp = await ApiService.changePassword(body);

      if (resp?['data']?['status'] == 200) {
        await SuccessAlert.show(
          context,
          title: 'บันทึกสำเร็จ',
          desc: '',
          autoDismissSeconds: 2,
        );

        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      final raw = e.toString();
      final match = RegExp(r'"message":"(.*?)"').firstMatch(raw);
      final message = match?.group(1) ?? 'เกิดข้อผิดพลาด';

      await DangerousAlert.show(
        context,
        title: message,
        confirmText: 'ลองใหม่',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _passwordOldController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text(
              'เปลี่ยนรหัสผ่าน',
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
                    const SectionTitle(text: 'กรอกรหัสผ่านใหม่เพื่อเข้าใช้งาน'),
                    const SizedBox(height: 16),

                    // ---------- Old Password ----------
                    const LabelWithAsterisk(
                      text: 'รหัสผ่านเดิม',
                      showAsterisk: true,
                    ),
                    const SizedBox(height: 16),
                    RoundedTextField(
                      controller: _passwordOldController,
                      obscureText: true,
                      hintText: 'กรุณากรอกรหัสผ่านเดิม',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'กรุณากรอกรหัสผ่านเดิม';
                        }
                        if (value.length < 8) {
                          return 'รหัสผ่านต้องมีอย่างน้อย 8 ตัวอักษร';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // ---------- New Password ----------
                    const LabelWithAsterisk(
                      text: 'รหัสผ่านใหม่',
                      showAsterisk: true,
                    ),
                    const SizedBox(height: 16),
                    RoundedTextField(
                      controller: _passwordController,
                      hintText: 'กรุณากรอกรหัสผ่านใหม่',
                      obscureText: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'กรุณากรอกรหัสผ่านใหม่';
                        }
                        if (value.length < 8) {
                          return 'รหัสผ่านต้องมีอย่างน้อย 8 ตัวอักษร';
                        }
                        if (value == _passwordOldController.text) {
                          return 'รหัสผ่านใหม่ต้องไม่ซ้ำกับรหัสเดิม';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // ---------- Confirm Password ----------
                    const LabelWithAsterisk(
                      text: 'ยืนยันรหัสผ่านใหม่',
                      showAsterisk: true,
                    ),
                    const SizedBox(height: 16),
                    RoundedTextField(
                      controller: _passwordConfirmController,
                      hintText: 'กรุณากรอกยืนยันรหัสผ่านใหม่อีกครั้ง',
                      obscureText: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'กรุณากรอกยืนยันรหัสผ่านใหม่อีกครั้ง';
                        }
                        if (value != _passwordController.text) {
                          return 'รหัสผ่านไม่ตรงกัน';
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
                label: _isLoading ? 'กำลังบันทึก...' : 'บันทึก',
                onPressed: _canSubmit ? _onSubmit : null,
                backgroundColor: _canSubmit ? kGreenColor : kGrayLightColor,
                textColor: _canSubmit ? Colors.white : const Color(0xff4B5563),
              ),
            ),
          ),
        ),

        // ---------- Loading Overlay ----------
        if (_isLoading)
          Positioned.fill(
            child: AbsorbPointer(
              child: Container(
                color: Colors.black.withOpacity(0.35),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
          ),
      ],
    );
  }
}
