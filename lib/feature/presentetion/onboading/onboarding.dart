import 'package:flutter/material.dart';
import 'package:ganiea/core/route/app_routes.dart';
import 'package:ganiea/feature/widgets/custom_button.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class Onboarding extends StatelessWidget {
  const Onboarding({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(flex: 3),

              Image.asset('assets/icon/onboarding_logo.png'),

              const SizedBox(height: 20),

              Text(
                'GenieA',
                style: GoogleFonts.montserrat(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Your Digital Guardian',
                style: GoogleFonts.montserrat(color: Colors.grey, fontSize: 16),
              ),

              const Spacer(flex: 4),

              Text(
                'Always By Your Side.',
                style: GoogleFonts.montserrat(
                  fontSize: 24,
                  color: Color(0xff081363),
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Wherever you feel unsafe, help is just one tap away.\nYou are here to protect you.',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(color: Colors.grey, height: 1.5),
              ),

              const SizedBox(height: 30),

              Custom_BTN(
                title: "Log in",
                optap: () {
                  context.push(AppRoutes.login);
                },
              ),

              const SizedBox(height: 16),

              TextButton(
                onPressed: () {
                  context.push(AppRoutes.signup);
                },
                child: Column(
                  children: [
                    Text(
                      "Create an Account",
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Continue as a guest",
                      style: GoogleFonts.montserrat(color: Colors.grey),
                    ),
                  ],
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
