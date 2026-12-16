import 'package:flutter/foundation.dart';

import '../../features/auth/data/demo_auth_repository.dart';
import '../../features/auth/models/customer_profile.dart';
import '../../features/auth/models/demo_auth_models.dart';
import '../../features/home/data/demo_home_repository.dart';
import '../../features/home/models/home_models.dart';
import '../router/customer_routes.dart';

/// Shared state controller for Customer auth, location demo, and home view.
class CustomerSessionController extends ChangeNotifier {
  CustomerSessionController({
    DemoAuthRepository? authRepository,
    DemoHomeRepository? homeRepository,
    CustomerProfile? initialProfile,
    DemoLocationStatus initialLocationStatus = DemoLocationStatus.unknown,
  }) : _authRepository = authRepository ?? LocalDemoAuthRepository(),
       _homeRepository = homeRepository ?? const LocalDemoHomeRepository(),
       _currentCustomer = initialProfile,
       _locationStatus = initialLocationStatus;

  final DemoAuthRepository _authRepository;
  final DemoHomeRepository _homeRepository;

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

  DemoLocationStatus get locationStatus => _locationStatus;
  bool get isLocationLoading => _isLocationLoading;

  bool get isHomeLoading => _isHomeLoading;
  String? get homeError => _homeError;
  DemoHomeSnapshot? get homeSnapshot => _homeSnapshot;
  bool get isOfflineSimulated => _isOfflineSimulated;

  CustomerProfile get effectiveCustomer =>
      _currentCustomer ??
      const CustomerProfile(
        id: 'cust-demo-preview',
        name: LocalDemoAuthRepository.defaultDemoName,
        phone: LocalDemoAuthRepository.defaultDemoPhone,
      );

  /// Evaluates demo session state on Splash and returns the target route.
  Future<String> checkInitialSession() async {
    _isCheckingSession = true;
    notifyListeners();

    try {
      if (_currentCustomer != null) {
        return CustomerRoutes.home;
      }
      final hasSession = await _authRepository.hasActiveDemoSession();
      if (hasSession && _authRepository is LocalDemoAuthRepository) {
        _currentCustomer = _authRepository.activeProfile;
      }
      return isAuthenticated ? CustomerRoutes.home : CustomerRoutes.login;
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
    if (_authError == null) return;
    _authError = null;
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
      await _authRepository.clearDemoSession();
      _currentCustomer = null;
      _pendingPhone = '';
      _pendingName = '';
      _otpChallenge = null;
      _authStep = AuthFlowStep.phoneInput;
      _isAuthLoading = false;
      _authError = null;
      _authNotice = 'Sesi demo telah diakhiri. Silakan masuk kembali.';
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
