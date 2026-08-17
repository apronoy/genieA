import 'package:flutter/material.dart';
import 'package:ganiea/core/route/app_routes.dart';
import 'package:ganiea/feature/widgets/appbar.dart';
import 'package:ganiea/feature/widgets/custom_textfield.dart';
import 'package:ganiea/feature/widgets/custom_button.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F9FF),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                AppHeader(),

                Image.asset("assets/icon/onboarding_logo.png", width: 90),

                const SizedBox(height: 15),

                Text(
                  "Sign Up",
                  style: GoogleFonts.montserrat(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  "Please Create your account to connect\n"
                  "to the GeniA network.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(color: Colors.black54),
                ),

                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      CustomTextField(hintText: 'First Name'),

                      const SizedBox(height: 12),
                      CustomTextField(hintText: 'Last Name'),

                      const SizedBox(height: 12),
                      CustomTextField(hintText: 'Email (Optional)'),
                      const SizedBox(height: 12),
                      CustomTextField(
                        hintText: '+880 0174 4259 383',

                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        hintText: 'Password',

                        obscureText: true,
                        prefixIcon: Icon(Icons.lock),
                        suffixIcon: Icon(Icons.visibility_outlined),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        hintText: 'Confirmed Password',

                        obscureText: true,
                        prefixIcon: Icon(Icons.lock),

                        suffixIcon: Icon(Icons.visibility_outlined),
                      ),
                      const SizedBox(height: 12),

                      const SizedBox(height: 20),

                      Custom_BTN(
                        optap: () {
                          context.push(AppRoutes.otpverfy);
                        },
                        title: 'Sing Up',
                      ),

                      const SizedBox(height: 20),

                      GestureDetector(
                        onTap: () {
                          context.pop();
                        },
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(color: Colors.black54),
                            children: [
                              TextSpan(
                                text: "Already registered? ",
                                style: GoogleFonts.montserrat(
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text: "Log In",
                                style: GoogleFonts.montserrat(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
