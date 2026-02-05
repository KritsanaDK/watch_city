import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../providers/api_service.dart';
import '../../widgets/alert/dangerous_alert.dart';
import '../../widgets/button/circle_back_button.dart';
import '../../widgets/button/rounded_elevated_button.dart';
import '../../widgets/text/label_with_asterisk.dart';
import '../../widgets/text/rounded_text_field.dart';
import '../../widgets/text/section_title.dart';
import 'login_screen.dart';

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key, required this.verificationToken});

  final String verificationToken;

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();

  bool _isFormValid = false;

  bool get _canSubmit => _isFormValid;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onFieldChanged);
    _passwordConfirmController.addListener(_onFieldChanged);
  }

  // ---------------- Validation ----------------
  void _onFieldChanged() {
    final pass = _passwordController.text;
    final confirm = _passwordConfirmController.text;

    final isValid = pass.isNotEmpty && pass.length >= 8 && confirm == pass;

    if (isValid != _isFormValid && mounted) {
      setState(() => _isFormValid = isValid);
    }
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final password = _passwordController.text;

    try {
      final body = {
        'verificationToken': widget.verificationToken,
        'newPassword': password,
      };

      final resp = await ApiService.forgotPasswordReset(body);

      if (resp?['data']?['status'] == 200 && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    } catch (e) {
      final raw = e.toString();
      final match = RegExp(r'"message":"(.*?)"').firstMatch(raw);
      final message = match?.group(1) ?? 'เกิดข้อผิดพลาด';

      if (!mounted) return;

      await DangerousAlert.show(
        context,
        title: message,
        confirmText: 'กลับสู่หน้าหลัก',
      );
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'สร้างรหัสผ่านใหม่',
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
                const SectionTitle(
                  text: 'กรุณาสร้างรหัสผ่านของท่านใหม่อีกครั้ง',
                ),
                const SizedBox(height: 16),

                // ---------- Password ----------
                const LabelWithAsterisk(
                  text: 'รหัสผ่านใหม่',
                  showAsterisk: true,
                ),
                const SizedBox(height: 16),
                RoundedTextField(
                  controller: _passwordController,
                  hintText: 'รหัสผ่าน',
                  prefixIcon: Icons.key_outlined,
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'กรุณายืนยันรหัสผ่าน';
                    }
                    if (value != _passwordController.text) {
                      return 'รหัสผ่านไม่ตรงกัน';
                    }
                    return null; // ← ตรงกัน = ผ่าน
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
                  hintText: 'ยืนยันรหัสผ่านใหม่',
                  prefixIcon: Icons.key_outlined,
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'กรุณายืนยันรหัสผ่าน';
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
            label: 'ยืนยัน',
            onPressed: _canSubmit ? _onSubmit : null,
            backgroundColor: _canSubmit ? kGreenColor : kGrayLightColor,
            textColor: _canSubmit ? Colors.white : const Color(0xff4B5563),
          ),
        ),
      ),
    );
  }
}
