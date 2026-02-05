import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:watch_city/screens/register/register_security_screen.dart';
import 'package:watch_city/screens/register/register_staff_screen.dart';
import 'package:watch_city/widgets/alert/warning_reason_alert.dart';

import '../../constants/colors.dart';
import '../../providers/api_service.dart';
import '../../utils/secure_storage_keys.dart';
import '../../utils/secure_storage_util.dart';
import '../../widgets/alert/dangerous_alert.dart';
import '../../widgets/alert/success_alert.dart';
import '../../widgets/button/circle_back_button.dart';
import '../../widgets/button/rounded_elevated_button.dart';
import '../../widgets/text/label_with_asterisk.dart';
import '../../widgets/text/section_title.dart';
import '../../widgets/text/text_input.dart';

class RegisterPersonalScreen extends StatefulWidget {
  const RegisterPersonalScreen({
    super.key,
    required this.mode,
    required this.isStaff,
  });

  final String mode;
  final bool isStaff;

  @override
  State<RegisterPersonalScreen> createState() => _RegisterPersonalScreenState();
}

class _RegisterPersonalScreenState extends State<RegisterPersonalScreen> {
  final _formKey = GlobalKey<FormState>();

  // ---------------- Controllers ----------------
  final _firstName = TextEditingController(text: !kDebugMode ? "" : "A");
  final _lastName = TextEditingController(text: !kDebugMode ? "" : "B");
  final _email = TextEditingController(
    text: !kDebugMode ? "" : "admin@gmail.com",
  );
  final _phone = TextEditingController(text: !kDebugMode ? "" : "0812345678");
  final _idCard = TextEditingController(
    text: !kDebugMode ? "" : "1234567890123",
  );
  final _username = TextEditingController(text: !kDebugMode ? "" : "admin");
  final _password = TextEditingController(
    text: !kDebugMode ? "" : "Password123",
  );

  late final List<TextEditingController> _controllers;

  // ---------------- State ----------------
  bool _isLoading = false;
  String? _nationality;
  List<dynamic> _countries = [];

  // ---------------- Getter ----------------
  bool get isEditMode => widget.mode == 'edit';

  bool get isFormValid =>
      _formKey.currentState?.validate() == true && _nationality != null;

  // ---------------- Init ----------------
  @override
  void initState() {
    super.initState();

    _controllers = [
      _firstName,
      _lastName,
      _email,
      _phone,
      _idCard,
      _username,
      _password,
    ];

    for (final c in _controllers) {
      c.addListener(_rebuild);
    }

    _loadCountries();
    if (isEditMode) _loadProfile();
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  // ---------------- Validators ----------------
  String? _required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? 'กรุณากรอก$label' : null;

  String? _emailValidator(String? v) {
    final r = _required(v, 'อีเมล');
    if (r != null) return r;

    return RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$').hasMatch(v!)
        ? null
        : 'รูปแบบอีเมลไม่ถูกต้อง';
  }

  String? _phoneValidator(String? v) {
    final r = _required(v, 'เบอร์โทรศัพท์');
    if (r != null) return r;

    return v!.replaceAll(RegExp(r'\D'), '').length == 10
        ? null
        : 'เบอร์โทรศัพท์ไม่ถูกต้อง';
  }

  String? _idCardValidator(String? v) {
    final r = _required(v, 'บัตรประชาชน');
    if (r != null) return r;

    final digits = v!.replaceAll(RegExp(r'\D'), '');
    if (_nationality == 'TH' && digits.length != 13) {
      return 'เลขบัตรต้องมี 13 หลัก';
    }
    return null;
  }

  String? _passwordValidator(String? v) {
    final r = _required(v, 'รหัสผ่าน');
    if (r != null) return r;

    if (v!.length < 8) return 'รหัสผ่านต้องมีอย่างน้อย 8 ตัวอักษร';
    if (!RegExp(r'[A-Z]').hasMatch(v))
      return 'ต้องมีตัวพิมพ์ใหญ่อย่างน้อย 1 ตัว';
    if (!RegExp(r'[a-z]').hasMatch(v))
      return 'ต้องมีตัวพิมพ์เล็กอย่างน้อย 1 ตัว';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'ต้องมีตัวเลขอย่างน้อย 1 ตัว';
    return null;
  }

  // ---------------- API ----------------
  Future<void> _loadProfile() async {
    final token = await SecureStorageUtil.readString(
      SecureStorageKeys.accessToken,
    );
    if (token == null) return;

    final me = await ApiService.me('better-auth.session_token=$token');

    if (!mounted || me == null) return;

    final profile = me["data"]["data"];

    setState(() {
      _firstName.text = profile['firstName'] ?? '';
      _lastName.text = profile['lastName'] ?? '';
      _email.text = profile['email'] ?? '';
      _phone.text = profile['phoneNumber'] ?? '';
      _idCard.text = profile['nationalId'] ?? '';
      _username.text = profile['username'] ?? '';
      _nationality = profile['nationality'];
    });
  }

  Future<void> _loadCountries() async {
    try {
      final res = await ApiService.getCountries();
      if (!mounted) return;

      setState(() {
        _countries = res["data"]["data"]["countries"];
      });
    } catch (_) {}
  }

  // ---------------- Submit ----------------
  Future<void> _onSubmit() async {
    if (!isFormValid) {
      await DangerousAlert.show(
        context,
        title: 'ข้อมูลไม่ครบถ้วน',
        desc: 'กรุณากรอกข้อมูลให้ครบถ้วน',
      );
      return;
    }

    setState(() => _isLoading = true);

    final payload = {
      "mode": widget.mode,
      "firstName": _firstName.text,
      "lastName": _lastName.text,
      "email": _email.text,
      "password": _password.text,
      "username": _username.text,
      "nationalId": _idCard.text,
      "phoneNumber": _phone.text,
      "nationality": _nationality,
      "displayUsername": _username.text,
    };

    if (isEditMode) {
      try {
        final res = await ApiService.updateProfile(payload);

        final status = res?["data"]?["status"] as int?;

        if (status == 200 || status == 201) {
          final token = await SecureStorageUtil.readString(
            SecureStorageKeys.accessToken,
          );

          if (token == null) {
            throw Exception("Access token not found");
          }

          final me = await ApiService.me('better-auth.session_token=$token');

          final profile = me?["data"]?["data"];
          if (profile != null) {
            await SecureStorageUtil.writeObject(
              SecureStorageKeys.userProfile,
              profile,
            );
          }

          if (!context.mounted) return;

          await SuccessAlert.show(
            context,
            title: "สำเร็จ",
            desc: "บันทึกข้อมูลเรียบร้อย",
            autoDismissSeconds: 2,
          );

          if (context.mounted) {
            Navigator.of(context).pop();
          }
        } else {
          throw Exception("Update profile failed (status=$status)");
        }
      } catch (e) {
        if (!context.mounted) return;
      }
    } else {
      if (widget.isStaff == true) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RegisterStaffScreen(
              mode: widget.mode,
              isStaff: widget.isStaff,
              payload: payload,
            ),
          ),
        );
      } else {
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
    }

    if (mounted) setState(() => _isLoading = false);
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle(text: 'ข้อมูลส่วนตัว'),
                const SizedBox(height: 20),

                TextInput(
                  controller: _firstName,
                  inputTextTitle: 'ชื่อ',
                  inputHint: 'กรุณากรอกชื่อ',
                  validator: (v) => _required(v, 'ชื่อ'),
                ),
                TextInput(
                  controller: _lastName,
                  inputTextTitle: 'นามสกุล',
                  inputHint: 'กรุณากรอกนามสกุล',
                  validator: (v) => _required(v, 'นามสกุล'),
                ),
                TextInput(
                  controller: _email,
                  inputTextTitle: 'อีเมล',
                  inputHint: 'กรุณากรอก E-mail',
                  showAsterisk: false,
                  readOnly: isEditMode,
                ),
                TextInput(
                  controller: _phone,
                  inputTextTitle: 'เบอร์มือถือ',
                  inputHint: 'กรุณากรอกเบอร์มือถือ',
                  maxLength: 10,
                  validator: _phoneValidator,
                  readOnly: isEditMode,
                ),

                _buildNationalityField(),

                TextInput(
                  controller: _idCard,
                  inputTextTitle: 'เลขบัตรประจำตัวประชาชน',
                  inputHint: 'กรุณากรอกเลขบัตรประจำตัวประชาชน',
                  maxLength: _nationality == 'TH' ? 13 : 30,
                  keyboardType: TextInputType.number,
                  validator: _idCardValidator,
                  readOnly: isEditMode,
                ),

                const SectionTitle(text: 'ข้อมูลบัญชีผู้ใช้'),
                const SizedBox(height: 20),

                TextInput(
                  controller: _username,
                  inputTextTitle: 'ชื่อผู้ใช้',
                  inputHint: 'กรุณากรอกชื่อผู้ใช้',
                  readOnly: isEditMode,
                  validator: (v) => _required(v, 'ชื่อผู้ใช้'),
                ),

                if (!isEditMode)
                  TextInput(
                    controller: _password,
                    inputTextTitle: 'รหัสผ่าน',
                    inputHint: 'กรุณากรอกรหัสผ่าน',
                    obscureText: true,
                    validator: _passwordValidator,
                  ),

                const SizedBox(height: 24),

                RoundedElevatedButton(
                  label: isEditMode ? 'บันทึก' : 'ต่อไป',
                  isLoading: _isLoading,
                  backgroundColor: isFormValid ? kOrangeColor : kGrayLightColor,
                  textColor: kWhiteColor,
                  onPressed: _onSubmit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNationalityField() {
    return FormField<String>(
      validator: (_) => _nationality == null ? 'กรุณาเลือกสัญชาติ' : null,
      builder: (state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LabelWithAsterisk(text: 'สัญชาติ', showAsterisk: true),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _countries.map((c) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio<String>(
                      value: c['code'],
                      groupValue: _nationality,
                      onChanged: (v) {
                        setState(() => _nationality = v);
                        state.didChange(v);
                      },
                      enabled: !isEditMode,
                    ),
                    Text(c['labelTH']),
                    const SizedBox(width: 16),
                  ],
                );
              }).toList(),
            ),
          ),
          if (state.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                state.errorText!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}
