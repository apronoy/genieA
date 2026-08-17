import 'package:flutter/material.dart';
import 'package:ganiea/feature/widgets/custom_button.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class TermsCondition extends StatelessWidget {
  const TermsCondition({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [_backButton(context), _languageButton()],
                    ),

                    const SizedBox(height: 17),

                    Text(
                      'LAST UPDATED: JULY 2026',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF081363),
                      ),
                    ),

                    const SizedBox(height: 15),

                    _section(
                      '1. Agreement to Terms',
                      'By accessing or using the GenieA network, you agree to be bound by these Terms. If you disagree with any part of the terms, then you may not access the service.',
                    ),

                    _section(
                      '2. User Responsibities',
                      'You are responsible for safeguarding the password that you use to access the service and for any activities or actions under your password.',
                    ),

                    _section(
                      '3. Modifications',
                      'We reserve the right to modify or replace these Terms at any time. We will provide notice of any significant changes.',
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Custom_BTN(
                optap: () {
                  context.pop();
                },
                title: 'I Understand & Agree',
              ),
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20, left: 10, right: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF182033),
            ),
          ),

          const SizedBox(height: 3),

          Text(
            description,
            style: GoogleFonts.montserrat(
              fontSize: 10,
              height: 1.35,
              color: const Color(0xFF697386),
            ),
          ),
        ],
      ),
    );
  }

  Widget _backButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        width: 40,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.arrow_back, size: 17, color: Color(0xFF697386)),
      ),
    );
  }

  Widget _languageButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF080B91),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'EN',
              style: GoogleFonts.montserrat(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),

          const SizedBox(width: 7),

          Text(
            'বাংলা',
            style: GoogleFonts.notoSansBengali(
              fontSize: 10,
              color: const Color(0xFF697386),
            ),
          ),

          const SizedBox(width: 3),
        ],
      ),
    );
  }
}
