import 'package:flutter/material.dart';
import 'package:ganiea/core/route/app_routes.dart';
import 'package:ganiea/feature/presentetion/complete_Profile/face_liveness.dart';
import 'package:ganiea/feature/widgets/appbar.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class FaceVerificationPage extends StatefulWidget {
  const FaceVerificationPage({super.key});

  @override
  State<FaceVerificationPage> createState() => _FaceVerificationPageState();
}

class _FaceVerificationPageState extends State<FaceVerificationPage> {
  bool _verificationCompleted = false;

  Future<void> _openFaceVerification() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const FaceLivenessPage()),
    );

    if (result == true && mounted) {
      setState(() {
        _verificationCompleted = true;
      });
    }
  }

  void _continue() {
    if (!_verificationCompleted) return;

    context.push(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              AppHeader(),
              const SizedBox(height: 15),

              Text(
                'Face Verification',
                style: GoogleFonts.montserrat(
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF182033),
                ),
              ),

              const SizedBox(height: 10),

              Text(
                _verificationCompleted
                    ? 'Review your captured face.'
                    : 'Center your face inside the oval\nframe.',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 11,
                  height: 1.35,
                  color: const Color(0xFF697386),
                ),
              ),

              const SizedBox(height: 10),

              Expanded(
                child: Column(
                  children: [
                    _facePreview(),

                    const SizedBox(height: 25),

                    _instruction(
                      icon: Icons.lightbulb_outline,
                      text: 'Ensure good lighting on your face',
                    ),

                    const SizedBox(height: 8),

                    _instruction(
                      icon: Icons.link_off,
                      text: 'Remove glasses or accessories',
                    ),
                  ],
                ),
              ),

              _bottomButton(),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _facePreview() {
    return Container(
      width: 245,
      height: 245,
      decoration: BoxDecoration(
        color: const Color(0xFFFAFBFC),
        shape: BoxShape.circle,
        border: _verificationCompleted
            ? Border.all(color: const Color(0xFF20C86B), width: 1.5)
            : null,
      ),
      child: Center(
        child: Icon(
          _verificationCompleted ? Icons.verified : Icons.camera_alt,
          size: 35,
          color: _verificationCompleted
              ? const Color(0xFF20C86B)
              : const Color(0xFF18B6A3),
        ),
      ),
    );
  }

  Widget _instruction({required IconData icon, required String text}) {
    return Container(
      width: double.infinity,
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFFF5FAFC),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 22, color: Color(0xFF18B6A3)),
          ),

          const SizedBox(width: 9),

          Text(
            text,
            style: GoogleFonts.montserrat(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF39445A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomButton() {
    return GestureDetector(
      onTap: _verificationCompleted ? _continue : _openFaceVerification,
      child: Container(
        width: double.infinity,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF080B91),
          borderRadius: BorderRadius.circular(7),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          _verificationCompleted ? 'Continue' : "I'm Ready, Verify Face",
          style: GoogleFonts.montserrat(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
