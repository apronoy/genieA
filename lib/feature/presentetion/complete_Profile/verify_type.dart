import 'package:flutter/material.dart';
import 'package:ganiea/core/route/app_routes.dart';
import 'package:ganiea/feature/widgets/appbar.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class verify_type extends StatefulWidget {
  const verify_type({super.key});

  @override
  State<verify_type> createState() => _verify_typeState();
}

class _verify_typeState extends State<verify_type> {
  int selectedIndex = 0;

  final documents = [
    _Document('National ID (NID)', Icons.credit_card),
    _Document('Passport', Icons.person),
    _Document('Birth Certificate', Icons.description),
    _Document('Driving License', Icons.document_scanner),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F9FF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              AppHeader(),

              const SizedBox(height: 20),

              _identityIcon(),

              const SizedBox(height: 8),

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
                'Choose your document type to connect\n'
                'to the GenieA network.',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 11,
                  height: 1.35,
                  color: const Color(0xFF697386),
                ),
              ),

              const SizedBox(height: 50),

              ...List.generate(
                documents.length,
                (index) =>
                    _documentTile(document: documents[index], index: index),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _identityIcon() {
    return Container(
      width: 90,
      height: 80,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(
            color: Color(0xFF20C86B),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.verified_user_rounded,
            color: Colors.white,
            size: 25,
          ),
        ),
      ),
    );
  }

  Widget _documentTile({required _Document document, required int index}) {
    final selected = selectedIndex == index;
    final isNid = index == 0;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 15),
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF29A397) : const Color(0xFFF0F3F7),
          borderRadius: BorderRadius.circular(14),
          boxShadow: selected
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.025),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: selected ? Colors.white : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                document.icon,
                size: 17,
                color: selected
                    ? const Color(0xFF29A397)
                    : const Color(0xFFB9C4D3),
              ),
            ),

            const SizedBox(width: 11),

            Expanded(
              child: Text(
                document.title,
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : const Color(0xFFB5C0D0),
                ),
              ),
            ),

            if (selected && isNid)
              GestureDetector(
                onTap: () {
                  context.push(AppRoutes.NidCapturePage);
                },
                child: Icon(
                  selected ? Icons.chevron_right : Icons.chevron_right,
                  size: 17,
                  color: selected ? Colors.white : const Color(0xFFC4CEDB),
                ),
              )
            else
              Icon(
                selected ? Icons.chevron_right : Icons.chevron_right,
                size: 17,
                color: selected ? Colors.white : const Color(0xFFC4CEDB),
              ),
          ],
        ),
      ),
    );
  }
}

class _Document {
  final String title;
  final IconData icon;

  const _Document(this.title, this.icon);
}
