import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:watch_city/screens/register/register_condition_screen.dart';
import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../providers/api_service.dart';
import '../../utils/secure_storage_keys.dart';
import '../../utils/secure_storage_util.dart' show SecureStorageUtil;
import '../../widgets/alert/dangerous_alert.dart';
import '../../widgets/button/rounded_elevated_button.dart';
import '../../widgets/text/build_log.dart';
import '../../widgets/text/rounded_text_field.dart';
import '../../widgets/text/section_divider.dart';
import '../navigation_screen.dart';
import 'forgot_password_email_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController(
    text: !kDebugMode ? "" : "officer",
  );
  final _passwordController = TextEditingController(
    text: !kDebugMode ? "" : "aes123456",
  );

  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // =========================
  // Helpers
  // =========================
  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  bool _validateInputs() {
    if (_usernameController.text.trim().isEmpty) {
      _showSnack('กรุณากรอกบัญชีผู้ใช้หรือเลขบัตรประชาชน');
      return false;
    }
    if (_passwordController.text.isEmpty) {
      _showSnack('กรุณากรอกรหัสผ่าน');
      return false;
    }
    return true;
  }

  Future<void> _handleLogin() async {
    if (!_validateInputs()) return;

    setState(() => _isLoading = true);

    try {
      final resultLogin = await ApiService.signin(
        _usernameController.text.trim(),
        _passwordController.text,
      );

      String cookie = resultLogin['cookies']['better-auth.session_token'];

      print(cookie);

      if (resultLogin["data"]["status"] == 200) {
        await SecureStorageUtil.writeString(
          SecureStorageKeys.accessToken,
          cookie,
        );

        final resultMe = await ApiService.me(
          'better-auth.session_token=' + cookie,
        );

        final token = await FirebaseMessaging.instance.getToken();

        await SecureStorageUtil.writeString(
          SecureStorageKeys.firebase,
          token.toString(),
        );

        //
        print("token : " + token.toString());
        //
        final pushToken = await ApiService.pushToken(token.toString());
        //
        print(pushToken);

        if (resultMe["data"]["status"] == 200) {
          await SecureStorageUtil.writeObject(
            SecureStorageKeys.userProfile,
            resultMe["data"]["data"],
          );

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const NavigationScreen(currentPageIndex: 0),
            ),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;

      print(e);

      await DangerousAlert.show(
        context,
        title: 'ชื่อผู้ใช้ / อีเมล หรือ รหัสผ่าน ไม่ถูกต้อง',
        desc: 'กรุณาลองใหม่อีกครั้ง',
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleForgotPassword() async {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ForgotPasswordEmailScreen()),
    );
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 10,
            right: 0,
            child: Image.asset("assets/images/Ellipse 1.png"),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    BuildLogo(
                      title: 'ยินดีต้อนรับ :)',
                      subtitle: "เข้าสู่ระบบหรือลงทะเบียนเพื่อเข้าใช้งาน",
                    ),
                    const SizedBox(height: 20),
                    _buildLoginForm(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: RoundedElevatedButton(
            label: "ลงทะเบียนสำหรับเจ้าหน้าที่",
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const RegisterConditionScreen(isStaff: true),
              ),
            ),
            backgroundColor: Colors.transparent,
            textColor: kOrangeColor,
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      children: [
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: const Text(
            "ชื่อบัญชีผู้ใช้หรืออีเมล",
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 10),
        RoundedTextField(
          controller: _usernameController,
          hintText: "ชื่อบัญชีผู้ใช้ หรือ อีเมล",
          prefixIcon: Icons.person_pin,
          showClear: true,
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: const Text(
            "รหัสผ่าน",
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 10),
        RoundedTextField(
          controller: _passwordController,
          hintText: "รหัสผ่าน",
          prefixIcon: Icons.key_outlined,
          obscureText: true,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _isLoading ? null : _handleForgotPassword,
            child: const Text(
              "ลืมรหัสผ่าน?",
              style: TextStyle(color: kGreenColor, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 16),
        RoundedElevatedButton(
          label: "เข้าสู่ระบบ",
          onPressed: _isLoading ? null : _handleLogin,
          isLoading: _isLoading,
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 15),
          child: SectionDivider(text: 'หรือ', dividerColor: Color(0xffD1D5DB)),
        ),
        RoundedElevatedButton(
          label: "ลงทะเบียนบัญชีผู้ใช้",
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const RegisterConditionScreen(isStaff: false),
            ),
          ),
          backgroundColor: kWhiteColor,
          textColor: kGreenColor,
          side: const BorderSide(color: kGreenColor),
        ),
      ],
    );
  }
}
