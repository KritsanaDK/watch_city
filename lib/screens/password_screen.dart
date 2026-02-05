// dart
import 'package:flutter/material.dart';

import '../widgets/button/rounded_elevated_button.dart';
import '../widgets/text/text_input.dart';

class PasswordScreen extends StatefulWidget {
  const PasswordScreen({super.key});

  @override
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen> {
  final TextEditingController controllerNewPassword = TextEditingController();
  final TextEditingController controllerComfirmPassword =
      TextEditingController();
  final String inputTextTitleNewPassword = "รหัสผ่านใหม่";
  final String inputTextTitleConfirmPassword = "ยืนยันรหัสผ่านใหม่อีกครั้ง";
  final String inputHintNewPassword = "กรุณากรอกรหัสผ่านใหม่";
  final String inputHintConfirmPassword = "กรุณากรอกยืนยันรหัสผ่านใหม่อีกครั้ง";

  @override
  void dispose() {
    controllerNewPassword.dispose();
    controllerComfirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        ),
        title: const Text('สร้างรหัสผ่านใหม่'),
      ),
      body: Stack(
        children: [
          Positioned(
            top: 10,
            right: 0,
            child: Image.asset("assets/images/Ellipse 1.png"),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: const Text(
                      "สร้างรหัส Password ใหม่",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.center,
                    child: const Text("กรอกรหัส Password ใหม่เพื่อเข้าใช้งาน"),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        TextInput(
                          controller: controllerNewPassword,
                          inputHint: inputHintNewPassword,
                          inputTextTitle: inputTextTitleNewPassword,
                          obscureText: true,
                        ),
                        const SizedBox(height: 8),
                        TextInput(
                          controller: controllerComfirmPassword,
                          inputHint: inputHintConfirmPassword,
                          inputTextTitle: inputTextTitleConfirmPassword,
                          obscureText: true,
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: SizedBox()),
                  RoundedElevatedButton(
                    borderRadius: 16,
                    label: "บันทึก",
                    onPressed: () {
                      // Handle save new password action
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
