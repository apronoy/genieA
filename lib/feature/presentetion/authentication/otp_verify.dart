import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ganiea/core/provider/todo_provider.dart';
import 'package:ganiea/core/route/app_routes.dart';
import 'package:ganiea/feature/widgets/appbar.dart';
import 'package:ganiea/feature/widgets/otp_box.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class VerificationPage extends StatelessWidget {
  const VerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TodoProvider(otpValiditySeconds: 120),
      child: const _VerificationView(),
    );
  }
}

class _VerificationView extends StatefulWidget {
  const _VerificationView();

  @override
  State<_VerificationView> createState() => _VerificationViewState();
}

class _VerificationViewState extends State<_VerificationView> {
  final List<TextEditingController> controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

  final List<FocusNode> focusNodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }

    for (final focusNode in focusNodes) {
      focusNode.dispose();
    }

    super.dispose();
  }

  void _onOtpChanged(BuildContext context, String value, int index) {
    if (value.isNotEmpty) {
      if (index < 5) {
        focusNodes[index + 1].requestFocus();
      }
    }

    if (value.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }

    final otp = controllers.map((e) => e.text).join();

    context.read<TodoProvider>().updateOtp(otp);
  }

  void _handleBackspace(BuildContext context, int index) {
    if (controllers[index].text.isEmpty && index > 0) {
      controllers[index - 1].clear();
      focusNodes[index - 1].requestFocus();

      final otp = controllers.map((e) => e.text).join();

      context.read<TodoProvider>().updateOtp(otp);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                AppHeader(),
                const SizedBox(height: 28),

                SvgPicture.asset(
                  'assets/icon/image4.svg',
                  height: 50,
                  width: 50,
                  color: Colors.amber,
                ),
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 38,
                        height: 58,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: const Color(0xFF0066B3),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 6),
                            child: SizedBox(
                              width: 10,
                              height: 2,
                              child: ColoredBox(color: Color(0xFF0066B3)),
                            ),
                          ),
                        ),
                      ),

                      Positioned(
                        right: 3,
                        top: 2,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0071BC),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF004F91),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.mail_outline,
                            color: Colors.white,
                            size: 23,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  'Verification',
                  style: GoogleFonts.montserrat(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Enter the 6-digit code sent to',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  '+8801744 79383',
                  style: GoogleFonts.montserrat(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF081363),
                  ),
                ),

                const SizedBox(height: 19),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: List.generate(6, (index) {
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: index == 5 ? 0 : 5),
                          child: OtpBox(
                            controller: controllers[index],
                            focusNode: focusNodes[index],
                            onChanged: (value) {
                              _onOtpChanged(context, value, index);
                            },
                            onBackspace: () {
                              _handleBackspace(context, index);
                            },
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 18),

                Consumer<TodoProvider>(
                  builder: (context, provider, child) {
                    if (provider.isTimerRunning) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 13,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'Resend code in ',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          Text(
                            provider.formattedTime,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF081363),
                            ),
                          ),
                        ],
                      );
                    }

                    return GestureDetector(
                      onTap: () {
                        for (final controller in controllers) {
                          controller.clear();
                        }

                        focusNodes[0].requestFocus();

                        provider.resendOtp();
                      },
                      child: const Text(
                        'Resend OTP',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0066B3),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  child: Consumer<TodoProvider>(
                    builder: (context, provider, child) {
                      final isEnabled = provider.isOtpComplete;

                      return SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: isEnabled
                              ? () {
                                  context.push(AppRoutes.regiscomplete);
                                  provider.verifyOtp();
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: isEnabled
                                ? Color(0xFF0000B2)
                                : Color(0xFF0A1884),
                            disabledBackgroundColor: const Color(0xFF9AAAC0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            'Verify Account',
                            style: GoogleFonts.montserrat(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    },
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
