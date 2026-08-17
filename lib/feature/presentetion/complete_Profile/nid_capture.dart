import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:ganiea/core/route/app_routes.dart';
import 'package:ganiea/feature/presentetion/complete_Profile/camera.dart';
import 'package:ganiea/feature/widgets/appbar.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class NidCapturePage extends StatefulWidget {
  const NidCapturePage({super.key});

  @override
  State<NidCapturePage> createState() => _NidCapturePageState();
}

class _NidCapturePageState extends State<NidCapturePage> {
  XFile? _frontImage;
  XFile? _backImage;

  bool get hasFrontImage => _frontImage != null;
  bool get hasBackImage => _backImage != null;

  bool get canContinue => hasFrontImage && hasBackImage;

  Future<void> _openCamera(NidSide side) async {
    final image = await Navigator.push<XFile>(
      context,
      MaterialPageRoute(builder: (_) => NidCameraPage(side: side)),
    );

    if (image == null || !mounted) return;

    setState(() {
      if (side == NidSide.front) {
        _frontImage = image;
      } else {
        _backImage = image;
      }
    });
  }

  Future<void> _continue() async {
    if (!canContinue) return;

    context.push(AppRoutes.FaceVerificationPage);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(15),
          child: Column(
            children: [
              AppHeader(),
              const SizedBox(height: 40),

              Text(
                'Verify Identity',
                style: GoogleFonts.montserrat(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF182033),
                ),
              ),

              const SizedBox(height: 3),

              Text(
                'Review your captured Identity\nCard photo',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 10,
                  height: 1.35,
                  color: const Color(0xFF697386),
                ),
              ),

              const SizedBox(height: 10),

              _previewInput(title: 'NID Number Preview'),

              const SizedBox(height: 14),

              Expanded(
                child: Column(
                  children: [
                    _captureBox(image: _frontImage, side: NidSide.front),

                    if (hasFrontImage) ...[
                      const SizedBox(height: 10),

                      _captureBox(image: _backImage, side: NidSide.back),
                    ],
                  ],
                ),
              ),

              if (!hasFrontImage)
                _openCameraButton(onTap: () => _openCamera(NidSide.front))
              else
                _bottomButtons(),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _previewInput({required String title}) {
    return Container(
      width: double.infinity,
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        title,
        style: GoogleFonts.montserrat(
          fontSize: 12,
          color: const Color(0xFF9EABC0),
        ),
      ),
    );
  }

  Widget _captureBox({required XFile? image, required NidSide side}) {
    final hasImage = image != null;

    return GestureDetector(
      onTap: () => _openCamera(side),
      child: Container(
        width: double.infinity,
        height: 145,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF29A397), width: 1),
        ),
        child: hasImage
            ? ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Image.file(File(image.path), fit: BoxFit.cover),
              )
            : _emptyCaptureContent(side),
      ),
    );
  }

  Widget _emptyCaptureContent(NidSide side) {
    final isFront = side == NidSide.front;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.camera_alt, size: 25, color: Color(0xFF18B6A3)),

        const SizedBox(height: 7),

        Text(
          isFront
              ? 'Position your NID Front side in this frame'
              : 'Position your NID Back side in this frame',
          textAlign: TextAlign.center,
          style: GoogleFonts.montserrat(
            fontSize: 8,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF101A4A),
          ),
        ),

        const SizedBox(height: 2),

        Text(
          'and ensure proper lighting',
          style: GoogleFonts.montserrat(
            fontSize: 8,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF101A4A),
          ),
        ),
      ],
    );
  }

  Widget _openCameraButton({required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF080B91),
          borderRadius: BorderRadius.circular(7),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          'Open Camera',
          style: GoogleFonts.montserrat(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _bottomButtons() {
    return Row(
      children: [
        Expanded(
          child: _actionButton(
            title: 'Retake',
            enabled: true,
            onTap: () {
              setState(() {
                _frontImage = null;
                _backImage = null;
              });
            },
          ),
        ),

        const SizedBox(width: 8),

        Expanded(
          child: _actionButton(
            title: 'Continue',
            enabled: canContinue,
            onTap: canContinue ? _continue : null,
          ),
        ),
      ],
    );
  }

  Widget _actionButton({
    required String title,
    required bool enabled,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: enabled ? const Color(0xFF080B91) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF080B91)),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: GoogleFonts.montserrat(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: enabled ? Colors.white : const Color(0xFF080B91),
          ),
        ),
      ),
    );
  }
}

enum NidSide { front, back }
