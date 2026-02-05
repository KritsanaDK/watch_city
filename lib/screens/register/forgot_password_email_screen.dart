import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../providers/api_service.dart';
import '../../widgets/alert/dangerous_alert.dart';
import '../../widgets/button/rounded_elevated_button.dart';
import '../../widgets/text/build_log.dart';
import '../../widgets/text/rounded_text_field.dart';
import 'forgot_password_question_screen.dart';

class ForgotPasswordEmailScreen extends StatefulWidget {
  const ForgotPasswordEmailScreen({super.key});

  @override
  State<ForgotPasswordEmailScreen> createState() =>
      _ForgotPasswordEmailScreenState();
}

class _ForgotPasswordEmailScreenState extends State<ForgotPasswordEmailScreen> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController(text: "");

  // ---------------- Lifecycle ----------------
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  // ---------------- Actions ----------------
  Future<void> _onSubmit() async {
    try {
      final body = {'emailOrUsername': _usernameController.text.trim()};
      final resp = await ApiService.forgotPasswordInitiate(body);
      String sessionToken = resp["data"]["data"]["sessionToken"];
      print(sessionToken);

      if (resp?['data']?['status'] == 200) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                ForgotPasswordQuestionScreen(sessionToken: sessionToken),
          ),
        );
      }
    } catch (e) {
      final raw = e.toString();
      final match = RegExp(r'"message":"(.*?)"').firstMatch(raw);
      final message = match?.group(1) ?? 'เกิดข้อผิดพลาด';

      await DangerousAlert.show(
        context,
        title: message,
        confirmText: 'กลับสู่หน้าหลัก',
      );
    }
  }

  // ---------------- UI ----------------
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
                    BuildLogo(title: 'ลืมรหัสผ่าน'),
                    const SizedBox(height: 20),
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
                    // _buildLoginForm(),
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
            label: "บันทึก",
            onPressed: _onSubmit,
            backgroundColor: kGreenColor,
            textColor: Colors.white,
          ),
        ),
      ),
    );
  }
}
