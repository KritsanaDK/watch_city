import 'package:flutter/material.dart';
import 'package:watch_city/screens/navigation_screen.dart';

import '../../constants/colors.dart';
import '../../model/security_answer.dart';
import '../../providers/api_service.dart';
import '../../utils/secure_storage_keys.dart';
import '../../utils/secure_storage_util.dart';
import '../../widgets/alert/dangerous_alert.dart';
import '../../widgets/alert/success_alert.dart';
import '../../widgets/button/circle_back_button.dart';
import '../../widgets/button/rounded_elevated_button.dart';
import '../../widgets/security/security_question_item.dart';

class RegisterSecurityScreen extends StatefulWidget {
  const RegisterSecurityScreen({
    super.key,
    required this.payload,
    required this.mode,
    required this.isStaff,
  });

  final Map<String, dynamic> payload;
  final String mode;
  final bool isStaff;

  @override
  State<RegisterSecurityScreen> createState() => _RegisterSecurityScreenState();
}

class _RegisterSecurityScreenState extends State<RegisterSecurityScreen> {
  final _formKey = GlobalKey<FormState>();

  // ---------------- State ----------------
  bool _isLoading = false;
  bool _loadingQuestions = false;

  List<dynamic> _securityQuestions = [];
  late final List<SecurityAnswer> _securityAnswers;

  // ---------------- Getter ----------------
  bool get isEditMode => widget.mode == 'edit';

  bool get isSecurityAnswerValid => _securityAnswers.every(
    (e) => e.questionId != null && e.answerController.text.trim().isNotEmpty,
  );

  void _onAnswerChanged() {
    if (mounted) setState(() {});
  }

  // ---------------- Init ----------------
  @override
  void initState() {
    super.initState();

    _securityAnswers = List.generate(3, (_) => SecurityAnswer());

    for (final s in _securityAnswers) {
      s.answerController.addListener(_onAnswerChanged);
    }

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
    if (_securityQuestions.isNotEmpty) return;

    setState(() => _loadingQuestions = true);
    try {
      final res = await ApiService.securityQuestionLists();
      if (!mounted) return;

      setState(() {
        _securityQuestions = res["data"]["data"]["securityQuestions"] ?? [];
      });
    } catch (_) {
      // optional: log error
    } finally {
      if (mounted) setState(() => _loadingQuestions = false);
    }
  }

  // ---------------- Submit ----------------
  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate() || !isSecurityAnswerValid) {
      await DangerousAlert.show(
        context,
        title: 'ไม่สามารถดำเนินการได้',
        desc: 'กรุณากรอกข้อมูลให้ครบถ้วน',
      );
      return;
    }

    setState(() => _isLoading = true);

    final payload = {
      ...widget.payload,
      "securityQuestions": _securityAnswers
          .map(
            (e) => {
              "questionId": e.questionId,
              "answer": e.answerController.text.trim().toString(),
            },
          )
          .toList(),
    };

    if (payload["email"] == "") {
      payload.remove("email");
    }

    // print(payload);

    try {
      final signup = widget.isStaff
          ? await ApiService.signupOfficer(payload)
          : await ApiService.signupUser(payload);

      print(signup);
      final cookie = signup['cookies']?['better-auth.session_token'];

      if (cookie == null) throw Exception('Token not found');

      await SecureStorageUtil.writeString(
        SecureStorageKeys.accessToken,
        cookie,
      );

      final me = await ApiService.me('better-auth.session_token=$cookie');

      if (me["data"]["status"] == 200 || me["data"]["status"] == 201) {
        await SecureStorageUtil.writeObject(
          SecureStorageKeys.userProfile,
          me["data"]["data"],
        );

        await SuccessAlert.show(
          context,
          title: "สำเร็จ",
          desc: "ลงทะเบียนสำเร็จ",
          autoDismissSeconds: 5,
        );

        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => const NavigationScreen(currentPageIndex: 0),
          ),
        );
      }
    } catch (e) {
      print(e);
      await DangerousAlert.show(
        context,
        title: 'ผิดพลาด',
        desc: 'ไม่สามารถดำเนินการได้\nกรุณาลองใหม่อีกครั้ง',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
            child: _buildSecurityStep(),
          ),
        ),
      ),
    );
  }

  Widget _buildSecurityStep() {
    if (_loadingQuestions) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'คำถามความปลอดภัย',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),

        for (int i = 0; i < _securityAnswers.length; i++)
          SecurityQuestionItem(
            index: i,
            questions: _securityQuestions,
            selectedIds: _securityAnswers
                .map((e) => e.questionId)
                .whereType<String>()
                .toList(),
            questionId: _securityAnswers[i].questionId,
            answerController: _securityAnswers[i].answerController,
            onQuestionChanged: (v) {
              setState(() => _securityAnswers[i].questionId = v);
            },
          ),

        const SizedBox(height: 30),

        RoundedElevatedButton(
          label: 'ลงทะเบียน',
          isLoading: _isLoading,
          backgroundColor: isSecurityAnswerValid
              ? kGreenColor
              : kGrayLightColor,
          textColor: kWhiteColor,
          onPressed: _onSubmit,
        ),
      ],
    );
  }
}
