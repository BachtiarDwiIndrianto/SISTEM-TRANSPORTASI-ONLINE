/// Active step inside the combined Login & OTP screen.
enum AuthFlowStep { phoneInput, otpVerification }

/// Simulated location permission state for Demo Mode (no live device GPS).
enum DemoLocationStatus { unknown, allowedDemo, skippedManual }

/// Simulated OTP challenge returned by [DemoAuthRepository].
class DemoOtpChallenge {
  const DemoOtpChallenge({
    required this.normalizedPhone,
    required this.maskedPhone,
    required this.demoOtpHint,
    required this.resendCooldownSeconds,
  });

  final String normalizedPhone;
  final String maskedPhone;
  final String demoOtpHint;
  final int resendCooldownSeconds;
}

/// Validation or authentication failure for local demo auth.
class DemoAuthException implements Exception {
  const DemoAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
