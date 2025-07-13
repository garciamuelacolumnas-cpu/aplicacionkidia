import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:kidia/src/features/auth/presentation/pages/login_page.dart';
import 'package:kidia/src/features/home/data/qr_generator_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePopup extends StatefulWidget {
  final String avatarUrl;
  final String email;
  final String name;
  final String lastName;
  final String tutorName;
  final String tutorLastName;
  final int age;
  final String uid;

  const ProfilePopup({
    super.key,
    required this.avatarUrl,
    required this.email,
    required this.name,
    required this.lastName,
    required this.tutorName,
    required this.tutorLastName,
    required this.age,
    required this.uid,
  });

  @override
  State<ProfilePopup> createState() => _ProfilePopupState();
}

class _ProfilePopupState extends State<ProfilePopup> {
  bool _showQr = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('confirm_logout_title'.tr()),
          content: Text('confirm_logout_content'.tr()),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('cancel'.tr()),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('logout'.tr()),
            ),
          ],
        );
      },
    );

    if (shouldSignOut == true) {
      await Supabase.instance.client.auth.signOut();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
                color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Cabecera con avatar e info
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 45,
                      backgroundImage: widget.avatarUrl.isNotEmpty
                          ? NetworkImage(widget.avatarUrl)
                          : null,
                      child: widget.avatarUrl.isEmpty
                          ? const Icon(Icons.person,
                              size: 50, color: Colors.white)
                          : null,
                      backgroundColor: Colors.white.withOpacity(0.1),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "${widget.name} ${widget.lastName}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(widget.email,
                        style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  const url =
                      'https://elcalvin14.github.io/delet.account.kidia.github.io/';
                  if (await canLaunchUrl(Uri.parse(url))) {
                    await launchUrl(Uri.parse(url),
                        mode: LaunchMode.externalApplication);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('snackbar_link_error'.tr())),
                    );
                  }
                },
                child: Text(
                  'confirm_delete_account'.tr(),
                  style: const TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                  "👨‍🏫 ${'tutor_label'.tr()} ${widget.tutorName} ${widget.tutorLastName}",
                  style: const TextStyle(fontSize: 16)),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                    "🎂 ${'patient_age_label'.tr()} ${widget.age} ${'years_label'.tr()}",
                    style: const TextStyle(fontSize: 16)),
              ),
              const SizedBox(height: 20),

              // Botón desplegable QR
              GestureDetector(
                onTap: () {
                  setState(() {
                    _showQr = !_showQr;
                  });
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.qr_code, color: Colors.blueAccent),
                    const SizedBox(width: 8),
                    Text(
                      _showQr ? "toggle_qr_hide".tr() : "toggle_qr_show".tr(),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blueAccent),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      _showQr
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: Colors.blueAccent,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // QR Expandible
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 300),
                crossFadeState: _showQr
                    ? CrossFadeState.showFirst
                    : CrossFadeState.showSecond,
                firstChild: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          QRGeneratorService.generateQRCode(widget.uid, 180),
                          const SizedBox(height: 10),
                          Text(
                            "qr_scan_instruction".tr(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 13, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
                secondChild: const SizedBox.shrink(),
              ),
              const SizedBox(height: 10),

              // Botón cerrar sesión
              ElevatedButton.icon(
                onPressed: () => _confirmSignOut(context),
                icon: const Icon(Icons.logout, color: Colors.white),
                label: Text("logout".tr()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
