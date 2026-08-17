import 'dart:async';
import 'package:flutter/foundation.dart';

class TodoProvider extends ChangeNotifier {
  bool _isAgreed = false;

  bool get isAgreed => _isAgreed;

  void toggleAgreement(bool value) {
    _isAgreed = value;
    notifyListeners();
  }

  final int otpValiditySeconds;

  TodoProvider({this.otpValiditySeconds = 120}) {
    startTimer();
  }

  String _otp = '';
  int _remainingSeconds = 0;
  Timer? _timer;

  String get otp => _otp;

  int get remainingSeconds => _remainingSeconds;

  bool get isOtpComplete => _otp.length == 6;

  bool get isTimerRunning => _remainingSeconds > 0;

  String get formattedTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  void updateOtp(String value) {
    _otp = value;
    notifyListeners();
  }

  void startTimer() {
    _timer?.cancel();

    _remainingSeconds = otpValiditySeconds;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        timer.cancel();
        notifyListeners();
      }
    });
  }

  void resendOtp() {
    print('OTP resent');

    _otp = '';

    startTimer();
  }

  Future<void> verifyOtp() async {
    if (!isOtpComplete) return;

    print('Verifying OTP: $_otp');
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
