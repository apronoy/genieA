import 'package:flutter/material.dart' show DecoratedBox, BoxDecoration, LinearGradient, ElevatedButton, Colors;
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';

class Custom_BTN extends StatelessWidget {
  const Custom_BTN({super.key, required this.title,required this.optap});

  final String title;
  final  VoidCallback optap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: const LinearGradient(
            colors: [Color(0xFF0000B2), Color(0xFF0A1884)],
          ),
        ),
        child: ElevatedButton(
          onPressed:optap,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
          ),
          child: Text(
            title,
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
