import 'package:watch_city/screens/register/register_personal_screen.dart';
import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../constants/messages.dart';
import '../../widgets/button/accept_checkbox.dart';
import '../../widgets/button/circle_back_button.dart';
import '../../widgets/button/rounded_elevated_button.dart';

class RegisterConditionScreen extends StatefulWidget {
  const RegisterConditionScreen({super.key, required this.isStaff});

  final bool isStaff;

  @override
  State<RegisterConditionScreen> createState() =>
      _RegisterConditionScreenState();
}

class _RegisterConditionScreenState extends State<RegisterConditionScreen> {
  bool _accepted = false;

  void _toggleAccepted([bool? value]) {
    setState(() {
      _accepted = value ?? !_accepted;
    });
  }

  void _onNext() {
    if (!_accepted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            RegisterPersonalScreen(mode: 'register', isStaff: widget.isStaff),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "เงื่อนไขการใช้บริการ",
          style: const TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const CircleBackButton(),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 12),

              /// ===== Content =====
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    acceptMsg,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              /// ===== Checkbox =====
              AcceptCheckbox(value: _accepted, onChanged: _toggleAccepted),

              const SizedBox(height: 16),

              /// ===== Button =====
              RoundedElevatedButton(
                label: "ถัดไป",
                onPressed: _accepted ? _onNext : null,
                backgroundColor: _accepted ? kGreenColor : kGrayLightColor,
                textColor: _accepted ? kWhiteColor : kGrayColor,
                side: BorderSide(
                  color: _accepted ? kGreenColor : kGrayLightColor,
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
