import 'package:ganiea/core/route/app_routes.dart';
import 'package:ganiea/core/route/routes_name.dart';
import 'package:ganiea/feature/presentetion/SuccessPage/regi_success_page.dart';
import 'package:ganiea/feature/presentetion/complete_Profile/face_verify.dart';
import 'package:ganiea/feature/presentetion/complete_Profile/nid_capture.dart';
import 'package:ganiea/feature/presentetion/complete_Profile/verify_type.dart';
import 'package:ganiea/feature/presentetion/authentication/login.dart';
import 'package:ganiea/feature/presentetion/onboading/onboarding.dart';
import 'package:ganiea/feature/presentetion/authentication/otp_verify.dart';
import 'package:ganiea/feature/presentetion/privacyPolicy/condition.dart';
import 'package:ganiea/feature/presentetion/privacyPolicy/praivacyPolicy.dart';
import 'package:ganiea/feature/presentetion/authentication/signup.dart';
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.onboarding,

  routes: [
    GoRoute(
      path: AppRoutes.onboarding,
      name: RoutesName.onboarding,
      builder: (context, state) => Onboarding(),
    ),
    GoRoute(
      path: AppRoutes.login,
      name: RoutesName.login,
      builder: (context, state) => LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.signup,
      name: RoutesName.signup,
      builder: (context, state) => SignupPage(),
    ),
    GoRoute(
      path: AppRoutes.otpverfy,
      name: RoutesName.otpverify,
      builder: (context, state) => VerificationPage(),
    ),
    GoRoute(
      path: AppRoutes.privacyPolicy,
      name: RoutesName.privacyPolicy,
      builder: (context, state) => PrivacyPolicyPage(),
    ),
    GoRoute(
      path: AppRoutes.termsCondition,
      name: RoutesName.TermsCondition,
      builder: (context, state) => TermsCondition(),
    ),
    GoRoute(
      path: AppRoutes.verify_type,
      name: RoutesName.verify_type,
      builder: (context, state) => verify_type(),
    ),
    GoRoute(
      path: AppRoutes.NidCapturePage,
      name: RoutesName.NidCapturePage,
      builder: (context, state) => NidCapturePage(),
    ),
    GoRoute(
      path: AppRoutes.FaceVerificationPage,
      name: RoutesName.FaceVerificationPage,
      builder: (context, state) => FaceVerificationPage(),
    ),
    GoRoute(
      path: AppRoutes.regiscomplete,
      name: RoutesName.regiscomplete,
      builder: (context, state) => RegisComplete(),
    ),
  ],
);
