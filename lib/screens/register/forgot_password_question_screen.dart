import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../../model/security_answer.dart';
import '../../providers/api_service.dart';
import '../../widgets/alert/dangerous_alert.dart';
import '../../widgets/button/circle_back_button.dart';
import '../../widgets/button/rounded_elevated_button.dart';
import '../../widgets/security/security_question_item.dart';
import '../../widgets/text/section_title.dart';
import 'new_password_screen.dart';

class ForgotPasswordQuestionScreen extends StatefulWidget {
  const ForgotPasswordQuestionScreen({super.key, required this.sessionToken});

  final String sessionToken;

  @override
  State<ForgotPasswordQuestionScreen> createState() =>
      _ForgotPasswordQuestionScreenState();
}

class _ForgotPasswordQuestionScreenState
    extends State<ForgotPasswordQuestionScreen> {
  final _formKey = GlobalKey<FormState>();

  final List<SecurityAnswer> _securityAnswers = List.generate(
    1,
    (_) => SecurityAnswer(),
  );

  List<dynamic> _securityQuestions = [];
  int _warningCount = 0;

  // ---------------- Lifecycle ----------------
  @override
  void initState() {
    super.initState();
    _loadSecurityQuestions();
  }

  @override
  void dispose() {
    for (final s in _securityAnswers) {
      s.answerController.dispose();
    }
    super.dispose();
  }

  // ---------------- API ----------------
  Future<void> _loadSecurityQuestions() async {
    try {
      final res = await ApiService.securityQuestionLists();
      setState(() {
        _securityQuestions =
            res["data"]["data"]["securityQuestions"] as List<dynamic>;
      });
    } catch (_) {
      // handle error if needed
    }
  }

  // ---------------- Helpers ----------------
  List<String> get _selectedQuestionIds =>
      _securityAnswers.map((e) => e.questionId).whereType<String>().toList();

  bool get _canSubmit {
    final answer = _securityAnswers.first;
    return answer.questionId != null &&
        answer.answerController.text.trim().isNotEmpty &&
        (_formKey.currentState?.validate() ?? false);
  }

  // ---------------- Actions ----------------
  Future<void> _onSubmit() async {
    try {
      final body = {
        'sessionToken': widget.sessionToken,
        'questionId': _securityAnswers.first.questionId,
        'answer': _securityAnswers.first.answerController.text.trim(),
      };
      final resp = await ApiService.forgotPasswordVerify(body);
      String verificationToken = resp["data"]["data"]["verificationToken"];
      print(verificationToken);

      if (resp?['data']?['status'] == 200) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                NewPasswordScreen(verificationToken: verificationToken),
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
    final answer = _securityAnswers.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ลืมรหัสผ่าน', style: TextStyle(color: Colors.black)),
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
                  text: 'เลือกคำถามสำหรับกู้บัญชีหรือรหัสผ่าน',
                ),
                const SizedBox(height: 16),
                SecurityQuestionItem(
                  index: -1,
                  questions: _securityQuestions,
                  selectedIds: _selectedQuestionIds,
                  questionId: answer.questionId,
                  answerController: answer.answerController,
                  onQuestionChanged: (value) {
                    setState(() => answer.questionId = value);
                  },
                  onAnswerChanged: (_) {
                    setState(() {}); // refresh _canSubmit
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: RoundedElevatedButton(
            label: "ยืนยัน",
            onPressed: _canSubmit ? _onSubmit : null,
            backgroundColor: _canSubmit ? kGreenColor : kGrayLightColor,
            textColor: _canSubmit ? Colors.white : const Color(0xff4B5563),
          ),
        ),
      ),
    );
  }
}
