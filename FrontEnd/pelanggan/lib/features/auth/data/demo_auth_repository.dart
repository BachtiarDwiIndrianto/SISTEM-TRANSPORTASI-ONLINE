import '../models/customer_profile.dart';
import '../models/demo_auth_models.dart';

/// Contract for local demo authentication (no SMS/WhatsApp/API calls).
abstract class DemoAuthRepository {
  Future<bool> hasActiveDemoSession();

  String validateAndNormalizePhone(String rawInput);

  String maskPhone(String normalizedPhone);

  Future<DemoOtpChallenge> requestDemoOtp({
    required String phone,
    String? customerName,
  });

  Future<CustomerProfile> verifyDemoOtp({
    required String phone,
    required String otpCode,
    String? customerName,
  });

  Future<void> clearDemoSession();
}

/// Pure local mock implementation for Tahap 3C Demo Mode.
class LocalDemoAuthRepository implements DemoAuthRepository {
  LocalDemoAuthRepository({
    this.simulatedDelay = const Duration(milliseconds: 250),
    bool initialAuthenticated = false,
    CustomerProfile? initialProfile,
  }) : _authenticated = initialAuthenticated,
       _activeProfile = initialProfile;

  /// Consistent demo OTP code documented for QA and demo testing.
  static const String demoOtpCode = '123456';
  static const String defaultDemoPhone = '081288402190';
  static const String defaultDemoName = 'Nadia Pratama';
  static const int otpLength = 6;

  final Duration simulatedDelay;
  bool _authenticated;
  CustomerProfile? _activeProfile;

  CustomerProfile? get activeProfile => _activeProfile;

  @override
  Future<bool> hasActiveDemoSession() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    return _authenticated && _activeProfile != null;
  }

  @override
  String validateAndNormalizePhone(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) {
      throw const DemoAuthException('Nomor telepon wajib diisi.');
    }

    final compact = trimmed.replaceAll(RegExp(r'[\s\-]'), '');
    if (!RegExp(r'^\+?[0-9]+$').hasMatch(compact)) {
      throw const DemoAuthException(
        'Nomor telepon hanya boleh berisi angka dan awalan +62 atau 08.',
      );
    }

    String normalized = compact;
    if (normalized.startsWith('+62')) {
      normalized = '0${normalized.substring(3)}';
    } else if (normalized.startsWith('62')) {
      normalized = '0${normalized.substring(2)}';
    }

    if (!normalized.startsWith('08')) {
      throw const DemoAuthException(
        'Gunakan nomor HP Indonesia yang diawali 08 atau +628.',
      );
    }

    if (normalized.length < 10 || normalized.length > 13) {
      throw const DemoAuthException(
        'Nomor telepon harus terdiri dari 10 sampai 13 digit.',
      );
    }

    return normalized;
  }

  @override
  String maskPhone(String normalizedPhone) {
    if (normalizedPhone.length < 8) return normalizedPhone;
    final body = normalizedPhone.startsWith('0')
        ? normalizedPhone.substring(1)
        : normalizedPhone;
    final prefix = body.substring(0, 3);
    final tail = body.substring(body.length - 4);
    return '+62 $prefix-****-$tail';
  }

  @override
  Future<DemoOtpChallenge> requestDemoOtp({
    required String phone,
    String? customerName,
  }) async {
    final normalized = validateAndNormalizePhone(phone);
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    return DemoOtpChallenge(
      normalizedPhone: normalized,
      maskedPhone: maskPhone(normalized),
      demoOtpHint: demoOtpCode,
      resendCooldownSeconds: 30,
    );
  }

  @override
  Future<CustomerProfile> verifyDemoOtp({
    required String phone,
    required String otpCode,
    String? customerName,
  }) async {
    final normalized = validateAndNormalizePhone(phone);
    final cleanedOtp = otpCode.trim();

    if (cleanedOtp.length != otpLength ||
        !RegExp(r'^[0-9]{6}$').hasMatch(cleanedOtp)) {
      throw const DemoAuthException(
        'Masukkan 6 digit kode OTP demo terlebih dahulu.',
      );
    }

    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (cleanedOtp != demoOtpCode) {
      throw const DemoAuthException(
        'Kode OTP salah. Gunakan kode demo 123456 untuk melanjutkan.',
      );
    }

    final resolvedName =
        (customerName != null && customerName.trim().isNotEmpty)
        ? customerName.trim()
        : defaultDemoName;

    final profile = CustomerProfile(
      id: 'cust-demo-001',
      name: resolvedName,
      phone: normalized,
      isDemo: true,
    );
    _authenticated = true;
    _activeProfile = profile;
    return profile;
  }

  @override
  Future<void> clearDemoSession() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    _authenticated = false;
    _activeProfile = null;
  }
}
