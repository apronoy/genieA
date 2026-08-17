import 'package:flutter/material.dart';
import 'package:ganiea/core/route/app_routes.dart';
import 'package:ganiea/feature/widgets/appbar.dart';
import 'package:ganiea/feature/widgets/custom_button.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F9FF),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              children: [
                AppHeader(),

                SizedBox(height: 50),
                
                Image.asset("assets/icon/onboarding_logo.png", width: 90),

                const SizedBox(height: 15),

                Text(
                  "Log In",
                  style: GoogleFonts.montserrat(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  "Please verify your identity to connect\n"
                  "to the GeniA network.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(color: Colors.black54),
                ),

                SizedBox(height: 20),

               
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
                      TextField(
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.phone_outlined),
                          hintText: "+880 0174 *** ***",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      TextField(
                        obscureText: true,
                        decoration: InputDecoration(
                          hintText: "Enter Password",
                          prefixIcon: Icon(Icons.password_outlined),
                          suffixIcon: const Icon(Icons.visibility_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(color: Colors.black54),
                            children: [
                              TextSpan(text: "Forgot Password? "),
                              TextSpan(
                                text: "Click Here",
                                style: GoogleFonts.montserrat(
                                  color: Color(0xff081363),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Custom_BTN(optap: () {}, title: 'Log in'),

                      const SizedBox(height: 50),

                      GestureDetector(
                        onTap: () {
                          context.push(AppRoutes.signup);
                        },
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(color: Colors.black54),
                            children: [
                              TextSpan(text: "Not registered yet? "),
                              TextSpan(
                                text: "Create an account",
                                style: GoogleFonts.montserrat(
                                  decoration: TextDecoration.underline,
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
