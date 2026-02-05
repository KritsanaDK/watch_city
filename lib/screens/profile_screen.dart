// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';

import 'package:watch_city/screens/register/change_password_screen.dart';
import 'package:watch_city/screens/register/login_screen.dart';
import 'package:watch_city/screens/register/register_personal_screen.dart';
import 'package:watch_city/screens/staff_info_screen.dart';

import '../providers/api_service.dart';
import '../utils/secure_storage_keys.dart';
import '../utils/secure_storage_util.dart';
import '../widgets/button/custom_eleveted_menu_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _userProfile;

  // ---------------- Init ----------------
  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // ---------------- Load profile ----------------
  Future<void> _loadProfile() async {
    final profile = await SecureStorageUtil.readObject(
      SecureStorageKeys.userProfile,
    );

    if (!mounted) return;

    setState(() {
      _userProfile = profile;
    });
  }

  // ---------------- Logout ----------------
  Future<void> _logout() async {
    await ApiService.signout();

    await SecureStorageUtil.clear();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    final fullName =
        '${_userProfile?['firstName'] ?? ''} ${_userProfile?['lastName'] ?? ''}'
            .trim();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),

            const Center(
              child: CircleAvatar(
                radius: 50,
                backgroundImage: AssetImage('assets/images/IMG_4573.PNG'),
              ),
            ),

            const SizedBox(height: 10),

            if (_userProfile != null)
              Center(
                child: Text(fullName, style: const TextStyle(fontSize: 20)),
              ),

            const SizedBox(height: 20),

            const Text(
              'ข้อมูลส่วนตัว',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),

            const SizedBox(height: 20),

            CustomElevatedMenuButton(
              title: 'แก้ไขข้อมูลส่วนตัว',
              leadingIcon: Icons.edit,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RegisterPersonalScreen(
                      mode: 'edit',
                      isStaff: false,
                    ),
                  ),
                ).then((_) => _loadProfile()); // refresh หลังแก้ไข
              },
            ),

            const SizedBox(height: 20),

            CustomElevatedMenuButton(
              title: 'เปลี่ยนรหัสผ่าน',
              leadingIcon: Icons.lock_outlined,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ChangePasswordScreen(),
                  ),
                );
              },
            ),

            if (_userProfile != null && (_userProfile!['officer'] != null))
              Column(
                children: [
                  const SizedBox(height: 20),
                  CustomElevatedMenuButton(
                    title: 'ข้อมูลเจ้าหน้าที่',
                    leadingIcon: Icons.person_pin_outlined,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StaffInfoScreen(
                            organization:
                                _userProfile!["officer"]["organization"],
                            positionName:
                                _userProfile!["officer"]["positionName"],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _logout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xffFF383C),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout, color: Colors.white),
                    SizedBox(width: 12),
                    Text(
                      'ออกจากระบบ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
