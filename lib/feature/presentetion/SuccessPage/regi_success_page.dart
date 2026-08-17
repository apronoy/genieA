import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ganiea/core/provider/todo_provider.dart';
import 'package:ganiea/core/route/app_routes.dart';
import 'package:ganiea/feature/presentetion/complete_Profile/verify_type.dart';
import 'package:ganiea/feature/presentetion/authentication/login.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class RegisComplete extends StatelessWidget {
  const RegisComplete({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            children: [
              const SizedBox(height: 30),
              Image.asset(
                'assets/icon/Regis_success.png',
                height: 200,
                width: 200,
              ),
              Text(
                'Registration Complete',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF182033),
                ),
              ),

              const SizedBox(height: 7),

              Text(
                'Your identity has been securely verified.\n'
                'Welcome to the GenieA network.',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 11,
                  height: 1.45,
                  color: const Color(0xFF697386),
                ),
              ),

              const Spacer(),

              Consumer<TodoProvider>(
                builder: (context, provider, child) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      left: 5,
                      right: 5,
                      bottom: 20,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: Checkbox(
                            value: provider.isAgreed,
                            onChanged: (value) {
                              provider.toggleAgreement(value ?? false);
                            },
                            activeColor: const Color(0xFF0066B3),
                            checkColor: Colors.white,
                            side: const BorderSide(
                              color: Color(0xFFD5DCE5),
                              width: 1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(3),
                            ),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),

                        const SizedBox(width: 5),

                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: GoogleFonts.montserrat(
                                fontSize: 9,
                                height: 1.5,
                                color: const Color(0xFF697386),
                              ),
                              children: [
                                TextSpan(
                                  text: 'By proceeding, I agree to the ',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.grey,
                                  ),
                                ),

                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: GestureDetector(
                                    onTap: () {
                                      context.push(AppRoutes.termsCondition);
                                    },
                                    child: Text(
                                      'Terms & Conditions',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 12,
                                        height: 1.5,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF081363),
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ),

                                TextSpan(
                                  text: ' and ',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.grey,
                                  ),
                                ),

                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: GestureDetector(
                                    onTap: () {
                                      context.push(AppRoutes.privacyPolicy);
                                    },
                                    child: Text(
                                      'Privacy Policy',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF081363),
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ),

                                const TextSpan(text: '.'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              Consumer<TodoProvider>(
                builder: (context, provider, child) {
                  return SizedBox(
                    width: double.infinity,
                    height: 47,
                    child: ElevatedButton(
                      onPressed: provider.isAgreed
                          ? () {
                              context.push(AppRoutes.verify_type);
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: Color(0xFF0000B2),
                        disabledBackgroundColor: const Color(0xFF9AAAC0),
                        disabledForegroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      child: Text(
                        'Complete Your Profile',
                        style: GoogleFonts.montserrat(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
