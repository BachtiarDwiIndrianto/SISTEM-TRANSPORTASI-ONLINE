import 'dart:async';

import 'package:flutter/foundation.dart';

import '../network/api_client.dart';
import '../services/api_service.dart';
import '../services/push_notification_service.dart';
import '../../features/auth/data/demo_auth_repository.dart';
import '../../features/auth/models/customer_profile.dart';
import '../../features/auth/models/demo_auth_models.dart';
import '../../features/home/data/demo_home_repository.dart';
import '../../features/home/models/home_models.dart';
import '../router/customer_routes.dart';

/// Shared state controller for Customer auth, location status, and home view.
class CustomerSessionController extends ChangeNotifier {
  CustomerSessionController({
    DemoAuthRepository? authRepository,
    DemoHomeRepository? homeRepository,
    CustomerProfile? initialProfile,
    DemoLocationStatus initialLocationStatus = DemoLocationStatus.unknown,
    Future<CustomerProfile?> Function()? restoreBackendSession,
  }) : _authRepository = authRepository ?? LocalDemoAuthRepository(),
       _homeRepository = homeRepository ?? const LocalDemoHomeRepository(),
       _restoreBackendSession =
           restoreBackendSession ?? ApiService.instance.restoreCustomerSession,
       _currentCustomer = initialProfile,
       _locationStatus = initialLocationStatus;

  final DemoAuthRepository _authRepository;
  final DemoHomeRepository _homeRepository;
  final Future<CustomerProfile?> Function() _restoreBackendSession;
  bool _hasBackendSession = false;

  bool _isCheckingSession = false;
  bool _isLoggingOut = false;
  bool _isAuthLoading = false;
  String? _authError;
  String? _authNotice;
  AuthFlowStep _authStep = AuthFlowStep.phoneInput;
  String _pendingPhone = '';
  String _pendingName = '';
  DemoOtpChallenge? _otpChallenge;
  CustomerProfile? _currentCustomer;

  DemoLocationStatus _locationStatus;
  bool _isLocationLoading = false;
  String _activeAreaLabel = 'Senayan';

  String? _backendOtpChallengeId;
  String? _backendOtpIdentifier;
  String? _backendOtpDevCode;
  String? _backendOtpPurpose;
  String? _pendingRegisterIdentity;
  String? _pendingRegisterPassword;
  int _otpResendCooldownSeconds = 0;

  bool _isHomeLoading = false;
  String? _homeError;
  DemoHomeSnapshot? _homeSnapshot;
  bool _isOfflineSimulated = false;
  int _homeLoadToken = 0;

  bool get isCheckingSession => _isCheckingSession;
  bool get isLoggingOut => _isLoggingOut;
  bool get isAuthLoading => _isAuthLoading;
  String? get authError => _authError;
  String? get authNotice => _authNotice;
  AuthFlowStep get authStep => _authStep;
  String get pendingPhone => _pendingPhone;
  String get pendingName => _pendingName;
  DemoOtpChallenge? get otpChallenge => _otpChallenge;

  CustomerProfile? get currentCustomer => _currentCustomer;
  bool get isAuthenticated => _currentCustomer != null;
  bool get hasBackendSession => _hasBackendSession;

  String? get backendOtpChallengeId => _backendOtpChallengeId;
  String? get backendOtpIdentifier => _backendOtpIdentifier;
  String? get backendOtpDevCode => _backendOtpDevCode;
  String? get backendOtpPurpose => _backendOtpPurpose;
  int get otpResendCooldownSeconds => _otpResendCooldownSeconds;
  bool get hasPendingBackendOtp => _backendOtpChallengeId != null;

  DemoLocationStatus get locationStatus => _locationStatus;
  bool get isLocationLoading => _isLocationLoading;
  String get activeAreaLabel => _activeAreaLabel;

  bool get isHomeLoading => _isHomeLoading;
  String? get homeError => _homeError;
  DemoHomeSnapshot? get homeSnapshot => _homeSnapshot;
  bool get isOfflineSimulated => _isOfflineSimulated;

  CustomerProfile get effectiveCustomer =>
      _currentCustomer ??
      const CustomerProfile(
        id: '',
        name: 'Pelanggan',
        phone: '',
        isDemo: false,
      );

  void setActiveAreaLabel(String label) {
    final trimmed = label.trim();
    if (trimmed.isEmpty || trimmed == _activeAreaLabel) return;
    _activeAreaLabel = trimmed;
    notifyListeners();
  }

  Future<bool> loginWithBackend({
    required String identity,
    required String password,
  }) async {
    _isAuthLoading = true;
    _authError = null;
    _authNotice = null;
    notifyListeners();

    try {
      final response = await ApiService.instance.auth.login(
        identity: identity,
        password: password,
      );
      final user = response['user'];
      if (user is! Map<String, Object?> || user['role'] != 'customer') {
        _authError = 'Akun ini bukan akun Customer.';
        return false;
      }

      await ApiService.instance.persistSession(response);
      _hasBackendSession = true;
      unawaited(PushNotificationService.instance.registerForSignedInCustomer());
      _currentCustomer = ApiService.instance.auth.profileFromLoginResponse(
        response,
      );
      _homeSnapshot = null;
      return true;
    } on ApiException catch (error) {
      _authError = error.message;
      return false;
    } catch (_) {
      _authError = 'Backend tidak dapat dijangkau. Periksa koneksi server.';
      return false;
    } finally {
      _isAuthLoading = false;
      notifyListeners();
    }
  }

  Future<bool> registerCustomerWithBackend({
    required String name,
    required String identity,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final trimmedIdentity = identity.trim();
    if (trimmedName.length < 2) {
      _authError = 'Nama lengkap minimal 2 karakter.';
      notifyListeners();
      return false;
    }
    if (trimmedIdentity.isEmpty) {
      _authError = 'Nomor HP atau email wajib diisi.';
      notifyListeners();
      return false;
    }
    if (password.length < 8) {
      _authError = 'Kata sandi minimal 8 karakter.';
      notifyListeners();
      return false;
    }

    final isEmail = trimmedIdentity.contains('@');
    _isAuthLoading = true;
    _authError = null;
    _authNotice = null;
    notifyListeners();

    try {
      final response = await ApiService.instance.auth.register(
        name: trimmedName,
        phone: isEmail ? null : trimmedIdentity,
        email: isEmail ? trimmedIdentity : null,
        password: password,
      );
      final challengeId = response['challengeId']?.toString();
      if (challengeId == null || challengeId.isEmpty) {
        _authError = 'Server tidak mengirim challenge OTP registrasi.';
        return false;
      }
      _backendOtpChallengeId = challengeId;
      _backendOtpIdentifier =
          response['identifier']?.toString() ?? trimmedIdentity;
      _backendOtpDevCode = response['devCode']?.toString();
      _backendOtpPurpose = 'REGISTRATION';
      _pendingRegisterIdentity = trimmedIdentity;
      _pendingRegisterPassword = password;
      _otpResendCooldownSeconds = 60;
      _authNotice =
          'Kode OTP 6 digit telah dikirim ke ${_backendOtpIdentifier!}.';
      return true;
    } on ApiException catch (error) {
      _authError = error.message;
      return false;
    } catch (_) {
      _authError = 'Backend tidak dapat dijangkau. Periksa koneksi server.';
      return false;
    } finally {
      _isAuthLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyBackendRegistrationOtp(String code) async {
    final challengeId = _backendOtpChallengeId;
    final trimmedCode = code.trim();
    if (challengeId == null || challengeId.isEmpty) {
      _authError = 'Sesi OTP tidak ditemukan. Silakan daftar ulang.';
      notifyListeners();
      return false;
    }
    if (!RegExp(r'^\d{6}$').hasMatch(trimmedCode)) {
      _authError = 'Masukkan 6 digit kode OTP.';
      notifyListeners();
      return false;
    }

    _isAuthLoading = true;
    _authError = null;
    _authNotice = null;
    notifyListeners();

    try {
      await ApiService.instance.auth.verifyOtp(
        challengeId: challengeId,
        code: trimmedCode,
      );
      final identity = _pendingRegisterIdentity;
      final password = _pendingRegisterPassword;
      clearBackendOtpState();
      if (identity != null &&
          identity.isNotEmpty &&
          password != null &&
          password.isNotEmpty) {
        _isAuthLoading = false;
        return await loginWithBackend(identity: identity, password: password);
      }
      _authNotice = 'Akun terverifikasi. Silakan masuk dengan kata sandi Anda.';
      return true;
    } on ApiException catch (error) {
      _authError = error.message;
      return false;
    } catch (_) {
      _authError = 'Verifikasi OTP gagal. Periksa koneksi server.';
      return false;
    } finally {
      _isAuthLoading = false;
      notifyListeners();
    }
  }

  Future<bool> resendBackendOtp() async {
    final challengeId = _backendOtpChallengeId;
    if (challengeId == null || challengeId.isEmpty) {
      _authError = 'Tidak ada tantangan OTP aktif.';
      notifyListeners();
      return false;
    }

    _isAuthLoading = true;
    _authError = null;
    _authNotice = null;
    notifyListeners();

    try {
      final response = await ApiService.instance.auth.resendOtp(
        challengeId: challengeId,
      );
      final newId = response['challengeId']?.toString();
      if (newId != null && newId.isNotEmpty) {
        _backendOtpChallengeId = newId;
      }
      _backendOtpIdentifier =
          response['identifier']?.toString() ?? _backendOtpIdentifier;
      _backendOtpDevCode = response['devCode']?.toString();
      _otpResendCooldownSeconds = 60;
      _authNotice =
          'Kode OTP baru telah dikirim ke ${_backendOtpIdentifier ?? 'akun Anda'}.';
      return true;
    } on ApiException catch (error) {
      _authError = error.message;
      return false;
    } catch (_) {
      _authError = 'Gagal mengirim ulang OTP. Periksa koneksi server.';
      return false;
    } finally {
      _isAuthLoading = false;
      notifyListeners();
    }
  }

  Future<bool> requestBackendPasswordReset({required String identity}) async {
    final trimmed = identity.trim();
    if (trimmed.isEmpty) {
      _authError = 'Masukkan nomor HP atau email terdaftar.';
      notifyListeners();
      return false;
    }

    _isAuthLoading = true;
    _authError = null;
    _authNotice = null;
    notifyListeners();

    try {
      final response = await ApiService.instance.auth.requestPasswordReset(
        identity: trimmed,
      );
      final challengeId = response['challengeId']?.toString();
      if (challengeId == null || challengeId.isEmpty) {
        _authError = 'Jika akun terdaftar, kode pemulihan dikirim. Pastikan nomor HP atau email benar.';
        return false;
      }
      _backendOtpChallengeId = challengeId;
      _backendOtpIdentifier = response['identifier']?.toString() ?? trimmed;
      _backendOtpDevCode = response['devCode']?.toString();
      _backendOtpPurpose = 'PASSWORD_RESET';
      _otpResendCooldownSeconds = 60;
      _authNotice = 'Kode OTP pemulihan dikirim ke ${_backendOtpIdentifier!}.';
      return true;
    } on ApiException catch (error) {
      _authError = error.message;
      return false;
    } catch (_) {
      _authError = 'Gagal meminta reset kata sandi. Periksa koneksi server.';
      return false;
    } finally {
      _isAuthLoading = false;
      notifyListeners();
    }
  }

  Future<bool> confirmBackendPasswordReset({
    required String code,
    required String newPassword,
  }) async {
    final challengeId = _backendOtpChallengeId;
    final trimmedCode = code.trim();
    if (challengeId == null || challengeId.isEmpty) {
      _authError = 'Sesi pemulihan OTP tidak ditemukan.';
      notifyListeners();
      return false;
    }
    if (!RegExp(r'^\d{6}$').hasMatch(trimmedCode)) {
      _authError = 'Masukkan 6 digit kode OTP.';
      notifyListeners();
      return false;
    }
    if (newPassword.length < 8) {
      _authError = 'Kata sandi baru minimal 8 karakter.';
      notifyListeners();
      return false;
    }

    _isAuthLoading = true;
    _authError = null;
    _authNotice = null;
    notifyListeners();

    try {
      await ApiService.instance.auth.confirmPasswordReset(
        challengeId: challengeId,
        code: trimmedCode,
        newPassword: newPassword,
      );
      clearBackendOtpState();
      _authNotice = 'Kata sandi berhasil diperbarui. Silakan masuk dengan kata sandi baru.';
      return true;
    } on ApiException catch (error) {
      _authError = error.message;
      return false;
    } catch (_) {
      _authError = 'Gagal memperbarui kata sandi. Periksa koneksi server.';
      return false;
    } finally {
      _isAuthLoading = false;
      notifyListeners();
    }
  }

  void clearBackendOtpState() {
    _backendOtpChallengeId = null;
    _backendOtpIdentifier = null;
    _backendOtpDevCode = null;
    _backendOtpPurpose = null;
    _pendingRegisterIdentity = null;
    _pendingRegisterPassword = null;
    _otpResendCooldownSeconds = 0;
    notifyListeners();
  }

  /// Restores a saved backend session before choosing the first route.
  Future<String> checkInitialSession() async {
    _isCheckingSession = true;
    notifyListeners();

    try {
      if (_currentCustomer == null && !_hasBackendSession) {
        _currentCustomer = await _restoreBackendSession();
        _hasBackendSession = _currentCustomer != null;
      }
      if (_currentCustomer != null) {
        if (_hasBackendSession) {
          unawaited(
            PushNotificationService.instance.registerForSignedInCustomer(),
          );
        }
        return CustomerRoutes.home;
      }
      return CustomerRoutes.login;
    } finally {
      _isCheckingSession = false;
      notifyListeners();
    }
  }

  /// Validates phone input and prepares the simulated OTP step.
  Future<bool> submitPhoneForOtp({
    required String phoneInput,
    String? customerName,
  }) async {
    _isAuthLoading = true;
    _authError = null;
    _authNotice = null;
    notifyListeners();

    try {
      final challenge = await _authRepository.requestDemoOtp(
        phone: phoneInput,
        customerName: customerName,
      );
      _pendingPhone = challenge.normalizedPhone;
      _pendingName = (customerName ?? '').trim();
      _otpChallenge = challenge;
      _authStep = AuthFlowStep.otpVerification;
      _authNotice =
          'Simulasi OTP lokal siap. Gunakan kode uji ${LocalDemoAuthRepository.demoOtpCode} (tidak mengirim SMS/WhatsApp).';
      return true;
    } on DemoAuthException catch (error) {
      _authError = error.message;
      return false;
    } finally {
      _isAuthLoading = false;
      notifyListeners();
    }
  }

  void switchToPhoneStep() {
    _authStep = AuthFlowStep.phoneInput;
    _authError = null;
    _authNotice = null;
    notifyListeners();
  }

  void clearAuthError() {
    if (_authError == null && _authNotice == null) return;
    _authError = null;
    _authNotice = null;
    notifyListeners();
  }

  Future<void> resendDemoOtp() async {
    if (_pendingPhone.isEmpty) return;
    _isAuthLoading = true;
    _authError = null;
    notifyListeners();
    try {
      final challenge = await _authRepository.requestDemoOtp(
        phone: _pendingPhone,
        customerName: _pendingName,
      );
      _otpChallenge = challenge;
      _authNotice =
          'Kode OTP demo diperbarui secara lokal: ${challenge.demoOtpHint} (simulasi tanpa SMS/WhatsApp).';
    } on DemoAuthException catch (error) {
      _authError = error.message;
    } finally {
      _isAuthLoading = false;
      notifyListeners();
    }
  }

  /// Verifies the simulated 6-digit OTP and creates the local demo session.
  Future<bool> verifyDemoOtp(String otpCode) async {
    if (_pendingPhone.isEmpty) {
      _authError = 'Masukkan nomor telepon terlebih dahulu.';
      _authStep = AuthFlowStep.phoneInput;
      notifyListeners();
      return false;
    }

    _isAuthLoading = true;
    _authError = null;
    _authNotice = null;
    notifyListeners();

    try {
      final profile = await _authRepository.verifyDemoOtp(
        phone: _pendingPhone,
        otpCode: otpCode,
        customerName: _pendingName,
      );
      _currentCustomer = profile;
      _homeSnapshot = null;
      return true;
    } on DemoAuthException catch (error) {
      _authError = error.message;
      return false;
    } finally {
      _isAuthLoading = false;
      notifyListeners();
    }
  }

  /// Updates the local demo profile only. No profile API is called.
  Future<bool> updateDemoProfile({
    required String name,
    required String phone,
  }) async {
    final trimmedName = name.trim();
    _authError = null;
    if (trimmedName.length < 2) {
      _authError = 'Nama minimal 2 karakter.';
      notifyListeners();
      return false;
    }

    String normalizedPhone;
    try {
      normalizedPhone = _authRepository.validateAndNormalizePhone(phone);
    } on DemoAuthException catch (error) {
      _authError = error.message;
      notifyListeners();
      return false;
    }

    final current = effectiveCustomer;
    _currentCustomer = current.copyWith(
      name: trimmedName,
      phone: normalizedPhone,
    );
    _authNotice = 'Profil demo diperbarui secara lokal.';
    notifyListeners();
    return true;
  }

  /// Grants simulated demo location permission without calling real GPS.
  Future<void> allowDemoLocation() async {
    _isLocationLoading = true;
    notifyListeners();
    try {
      _locationStatus = DemoLocationStatus.allowedDemo;
      await loadHomeData();
    } finally {
      _isLocationLoading = false;
      notifyListeners();
    }
  }

  /// Skips simulated location permission and sets manual pickup mode.
  Future<void> skipDemoLocation() async {
    _isLocationLoading = true;
    notifyListeners();
    try {
      _locationStatus = DemoLocationStatus.skippedManual;
      await loadHomeData();
    } finally {
      _isLocationLoading = false;
      notifyListeners();
    }
  }

  /// Loads Customer Home demo data with loading, error, and success states.
  Future<void> loadHomeData({bool simulateError = false}) async {
    final loadToken = ++_homeLoadToken;
    _isHomeLoading = true;
    _homeError = null;
    notifyListeners();

    try {
      final snapshot = await _homeRepository.fetchHomeSnapshot(
        profile: effectiveCustomer,
        locationStatus: _locationStatus,
        simulateError: simulateError,
      );
      if (loadToken == _homeLoadToken) _homeSnapshot = snapshot;
    } catch (error) {
      if (loadToken == _homeLoadToken) {
        _homeError = error.toString().replaceFirst('Exception: ', '');
      }
    } finally {
      if (loadToken == _homeLoadToken) {
        _isHomeLoading = false;
        notifyListeners();
      }
    }
  }

  void setOfflineSimulated(bool value) {
    if (_isOfflineSimulated == value) return;
    _isOfflineSimulated = value;
    notifyListeners();
  }

  Future<void> logoutDemo() async {
    _isLoggingOut = true;
    _homeLoadToken++;
    try {
      if (_hasBackendSession) {
        await PushNotificationService.instance.unregisterSignedInCustomer();
        await ApiService.instance.clearSession();
      } else {
        ApiService.instance.clearAccessToken();
      }
      _hasBackendSession = false;
      await _authRepository.clearDemoSession();
      _currentCustomer = null;
      _pendingPhone = '';
      _pendingName = '';
      _otpChallenge = null;
      _authStep = AuthFlowStep.phoneInput;
      clearBackendOtpState();
      _isAuthLoading = false;
      _authError = null;
      _authNotice = 'Sesi telah diakhiri. Silakan masuk kembali.';
      _locationStatus = DemoLocationStatus.unknown;
      _isLocationLoading = false;
      _homeSnapshot = null;
      _homeError = null;
      _isHomeLoading = false;
      _isOfflineSimulated = false;
      notifyListeners();
    } finally {
      _isLoggingOut = false;
    }
  }
}
