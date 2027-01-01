import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/push_notification_service.dart';
import '../data/driver_demo_repository.dart';
import '../models/driver_models.dart';

class DriverAppController extends ChangeNotifier {
  DriverAppController({ApiService? apiService})
    : _repository = const LocalDriverDemoRepository(),
      _apiService = apiService ?? ApiService.instance;

  final LocalDriverDemoRepository _repository;
  final ApiService _apiService;

  DriverProfile? _profile;
  DriverVerificationStatus _verificationStatus =
      DriverVerificationStatus.notSubmitted;
  final List<DriverVehicle> _vehicles = [];
  String? _selectedVehicleId;
  final Map<String, DriverDocumentStatus> _documents = {
    'KTP': DriverDocumentStatus.incomplete,
    'SIM': DriverDocumentStatus.incomplete,
    'STNK': DriverDocumentStatus.incomplete,
  };
  final Map<String, String?> _documentNotes = {};
  final List<DriverOrder> _orders = [];
  final List<DriverEarningEntry> _earnings = [];
  final List<DriverDemoNotification> _notifications = [];
  final List<DriverDemoHelpNote> _demoHelpNotes = [];
  List<Map<String, Object?>> _supportComplaints = const [];
  Map<String, Object?>? _award;

  bool _isAuthenticated = false;
  bool _isOnlineDemo = false;
  bool _hasBackendSession = false;
  bool _isSyncing = false;
  bool _isBusy = false;
  String? _syncError;
  String? _actionError;

  // Pending registration / OTP state for backend signup flow
  String? _pendingChallengeId;
  String? _pendingIdentity;
  String? _pendingPassword;
  String? _pendingDevOtp;

  Timer? _offerPollTimer;
  int _sequence = 0;
  int _offerSequence = 0;
  int _helpNoteSequence = 0;

  bool get isAuthenticated => _isAuthenticated;
  bool get hasBackendSession => _hasBackendSession;
  bool get isLocalSimulation =>
      _hasBackendSession &&
      (_profile?.email.endsWith('@simulasi.test') ?? false);
  bool get isOnlineDemo => _isOnlineDemo;
  bool get isOnline => _isOnlineDemo;
  bool get isSyncing => _isSyncing;
  bool get isBusy => _isBusy;
  String? get syncError => _syncError;
  String? get actionError => _actionError;

  String? get pendingChallengeId => _pendingChallengeId;
  String? get pendingIdentity => _pendingIdentity;
  String? get pendingDevOtp => _pendingDevOtp;

  DriverProfile? get profile => _profile;
  DriverVerificationStatus get verificationStatus => _verificationStatus;
  List<DriverVehicle> get vehicles => List.unmodifiable(_vehicles);
  Map<String, DriverDocumentStatus> get documents =>
      Map.unmodifiable(_documents);
  Map<String, String?> get documentNotes => Map.unmodifiable(_documentNotes);
  bool get documentsSubmitted => _documents.values.every(
    (status) =>
        status == DriverDocumentStatus.pending ||
        status == DriverDocumentStatus.approved,
  );
  bool get canSetOnlineDemo =>
      _isAuthenticated &&
      _verificationStatus == DriverVerificationStatus.approved &&
      _vehicles.isNotEmpty;
  List<DriverOrder> get orders => List.unmodifiable(_orders);
  List<DriverEarningEntry> get earnings => List.unmodifiable(_earnings);
  List<DriverDemoNotification> get notifications =>
      List.unmodifiable(_notifications);
  List<DriverDemoHelpNote> get demoHelpNotes =>
      List.unmodifiable(_demoHelpNotes);
  List<Map<String, Object?>> get supportComplaints =>
      List.unmodifiable(_supportComplaints);
  Map<String, Object?>? get award => _award == null
      ? null
      : Map<String, Object?>.unmodifiable(_award!);
  int get unreadNotificationCount =>
      _notifications.where((item) => !item.isRead).length;
  DriverVehicle? get activeVehicle =>
      _vehicles
          .where((vehicle) => vehicle.id == _selectedVehicleId)
          .firstOrNull ??
      _vehicles.where((vehicle) => vehicle.isPrimary).firstOrNull ??
      (_vehicles.isEmpty ? null : _vehicles.first);
  DriverOrder? get activeOrder => _orders
      .where(
        (item) =>
            item.status == DriverOrderStatus.accepted ||
            item.status == DriverOrderStatus.enRoute ||
            item.status == DriverOrderStatus.arrived ||
            item.status == DriverOrderStatus.inTrip,
      )
      .firstOrNull;
  List<DriverOrder> get offers => _orders
      .where((item) => item.status == DriverOrderStatus.offered)
      .toList(growable: false);
  List<DriverOrder> get history => _orders
      .where(
        (item) =>
            item.status == DriverOrderStatus.completed ||
            item.status == DriverOrderStatus.delivered ||
            item.status == DriverOrderStatus.cancelled,
      )
      .toList(growable: false);

  DriverOrder? orderById(String id) {
    for (final order in _orders) {
      if (order.id == id || order.offerId == id) return order;
    }
    return null;
  }

  void clearActionError() {
    if (_actionError == null) return;
    _actionError = null;
    notifyListeners();
  }

  static const String demoLoginId = 'DRIVER-DEMO-01';
  static const String demoLoginPassword = 'demo1234';
  static const String demoOtpCode = '123456';
  static const String demoName = 'Nara Demo';
  static const String demoEmail = 'driver.demo@example.invalid';
  static const String demoContact = 'Tidak dikumpulkan (DEMO)';

  // -------------------------------------------------------------------------
  // Backend (Supabase via Express API) auth & onboarding
  // -------------------------------------------------------------------------

  Future<String?> registerWithBackend({
    required String name,
    required String password,
    String? phone,
    String? email,
  }) async {
    _isBusy = true;
    _actionError = null;
    notifyListeners();
    try {
      final response = await _apiService.auth.register(
        name: name,
        password: password,
        phone: phone,
        email: email,
      );
      _pendingChallengeId = response['challengeId']?.toString();
      _pendingIdentity = (phone != null && phone.trim().isNotEmpty)
          ? phone.trim()
          : email?.trim();
      _pendingPassword = password;
      _pendingDevOtp = response['devCode']?.toString();
      return null;
    } on ApiException catch (error) {
      _actionError = error.message;
      return error.message;
    } catch (_) {
      const msg = 'Backend tidak dapat dijangkau. Periksa koneksi server.';
      _actionError = msg;
      return msg;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<String?> verifyBackendOtp(String code) async {
    final challengeId = _pendingChallengeId;
    if (challengeId == null || challengeId.isEmpty) {
      return 'Sesi OTP tidak ditemukan. Silakan daftar ulang.';
    }
    _isBusy = true;
    _actionError = null;
    notifyListeners();
    try {
      await _apiService.auth.verifyOtp(challengeId: challengeId, code: code);
      final identity = _pendingIdentity;
      final password = _pendingPassword;
      _pendingChallengeId = null;
      _pendingDevOtp = null;
      if (identity != null &&
          identity.isNotEmpty &&
          password != null &&
          password.isNotEmpty) {
        final loginError = await loginWithBackend(
          identity: identity,
          password: password,
        );
        _pendingIdentity = null;
        _pendingPassword = null;
        return loginError;
      }
      return null;
    } on ApiException catch (error) {
      _actionError = error.message;
      return error.message;
    } catch (_) {
      const msg = 'Verifikasi OTP gagal. Periksa koneksi server.';
      _actionError = msg;
      return msg;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<String?> resendBackendOtp() async {
    final challengeId = _pendingChallengeId;
    if (challengeId == null || challengeId.isEmpty) {
      return 'Sesi OTP tidak ditemukan.';
    }
    _isBusy = true;
    _actionError = null;
    notifyListeners();
    try {
      final response = await _apiService.auth.resendOtp(
        challengeId: challengeId,
      );
      _pendingChallengeId =
          response['challengeId']?.toString() ?? _pendingChallengeId;
      _pendingDevOtp = response['devCode']?.toString() ?? _pendingDevOtp;
      return null;
    } on ApiException catch (error) {
      _actionError = error.message;
      return error.message;
    } catch (_) {
      const msg = 'Gagal mengirim ulang OTP.';
      _actionError = msg;
      return msg;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<Map<String, Object?>?> requestPasswordReset(String identity) async {
    try {
      return await _apiService.auth.requestPasswordReset(identity: identity);
    } on ApiException catch (error) {
      _actionError = error.message;
      notifyListeners();
      return null;
    } catch (_) {
      _actionError = 'Backend tidak dapat dijangkau.';
      notifyListeners();
      return null;
    }
  }

  Future<String?> confirmPasswordReset({
    required String challengeId,
    required String code,
    required String newPassword,
  }) async {
    try {
      await _apiService.auth.confirmPasswordReset(
        challengeId: challengeId,
        code: code,
        newPassword: newPassword,
      );
      return null;
    } on ApiException catch (error) {
      return error.message;
    } catch (_) {
      return 'Gagal mengatur ulang kata sandi.';
    }
  }

  Future<String?> loginWithBackend({
    required String identity,
    required String password,
  }) async {
    try {
      final response = await _apiService.auth.login(
        identity: identity,
        password: password,
      );
      final user = response['user'];
      if (user is! Map<String, Object?> || user['role'] != 'driver') {
        return 'Akun ini bukan akun Driver.';
      }

      final token = response['accessToken']?.toString();
      if (token == null || token.isEmpty) {
        return 'Server tidak mengirim token sesi.';
      }

      _clearSessionData();
      _apiService.setAccessToken(token);
      _hasBackendSession = true;
      _profile = DriverProfile(
        id: user['id']?.toString() ?? '',
        name: user['name']?.toString() ?? 'Driver',
        phone: user['phone']?.toString() ?? '',
        email:
            user['email']?.toString() ??
            (identity.contains('@') ? identity.trim() : ''),
        isDemo: false,
      );
      _verificationStatus = _parseVerificationStatus(
        user['driverVerificationStatus']?.toString(),
      );
      _isAuthenticated = true;
      notifyListeners();

      unawaited(PushNotificationService.instance.registerForSignedInDriver());

      await refreshBackendDashboard();
      return null;
    } on ApiException catch (error) {
      return error.message;
    } catch (_) {
      return 'Backend tidak dapat dijangkau. Periksa koneksi server.';
    }
  }

  Future<void> refreshBackendDashboard() async {
    if (!_hasBackendSession) return;
    _isSyncing = true;
    _syncError = null;
    notifyListeners();
    final errors = <String>[];
    await _loadSection(
      _apiService.driver.getProfile,
      _applyBackendProfile,
      errors,
    );
    await _loadSection(
      _apiService.driver.getVerification,
      _applyBackendVerification,
      errors,
    );
    await _loadSection(
      _apiService.driver.listVehicles,
      _applyBackendVehicles,
      errors,
    );
    await _loadSection(
      () => _apiService.orders.listOrders(limit: 50),
      _applyBackendOrders,
      errors,
    );
    await _loadSection(
      () => _apiService.orders.listEarnings(limit: 50),
      _applyBackendEarnings,
      errors,
    );
    await _loadSection(
      () => _apiService.notifications.listNotifications(limit: 50),
      _applyBackendNotifications,
      errors,
    );
    await _loadAwardSilently();

    if (_verificationStatus == DriverVerificationStatus.approved &&
        _isOnlineDemo &&
        activeOrder == null) {
      await refreshBackendOffers(silent: true);
      _ensureOfferPolling();
    } else {
      _stopOfferPolling();
    }
    _syncError = errors.isEmpty ? null : errors.join('\n');
    _isSyncing = false;
    notifyListeners();
  }

  Future<void> _loadSection<T>(
    Future<T> Function() request,
    void Function(T) apply,
    List<String> errors,
  ) async {
    try {
      apply(await request());
    } on ApiException catch (error) {
      errors.add(error.message);
    } catch (_) {
      errors.add('Sebagian data gagal dimuat dari server.');
    }
  }

  Future<void> _loadAwardSilently() async {
    try {
      final response = await _apiService.driver.getAward();
      final candidate = response['award'];
      _award = candidate is Map<String, Object?>
          ? Map<String, Object?>.from(candidate)
          : null;
    } catch (_) {
      _award = null;
    }
  }

  Future<void> refreshBackendOffers({bool silent = false}) async {
    if (!_hasBackendSession ||
        !_isOnlineDemo ||
        _verificationStatus != DriverVerificationStatus.approved ||
        activeOrder != null) {
      return;
    }
    try {
      final offerRows = await _apiService.orders.listOffers();
      final mappedOffers = offerRows.map(_mapOfferRow).toList(growable: false);
      _orders.removeWhere((item) => item.status == DriverOrderStatus.offered);
      _orders.insertAll(0, mappedOffers);
      try {
        _applyBackendNotifications(
          await _apiService.notifications.listNotifications(limit: 50),
        );
      } catch (_) {}
      if (!silent) notifyListeners();
    } on ApiException catch (error) {
      if (!silent) {
        _actionError = error.message;
        notifyListeners();
      }
    } catch (_) {
      if (!silent) {
        _actionError = 'Gagal memuat tawaran pesanan.';
        notifyListeners();
      }
    }
  }

  Future<String?> updateProfileBackend({required String name}) async {
    final trimmed = name.trim();
    if (trimmed.length < 2) return 'Nama minimal 2 karakter.';
    if (!_hasBackendSession) {
      return updateDemoProfile(name: trimmed)
          ? null
          : 'Gagal memperbarui profil.';
    }
    _isBusy = true;
    _actionError = null;
    notifyListeners();
    try {
      final resp = await _apiService.driver.updateProfile(name: trimmed);
      _applyBackendProfile(resp);
      return null;
    } on ApiException catch (error) {
      _actionError = error.message;
      return error.message;
    } catch (_) {
      const msg = 'Gagal memperbarui profil ke server.';
      _actionError = msg;
      return msg;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<String?> submitDocumentBackend({
    required String documentType,
    required List<int> fileBytes,
    required String mimeType,
  }) async {
    if (!_hasBackendSession) return 'Tidak ada sesi database.';
    _isBusy = true;
    _actionError = null;
    notifyListeners();
    try {
      await _apiService.driver.submitDocument(
        documentType: documentType,
        fileBytes: fileBytes,
        mimeType: mimeType,
      );
      final verificationResp = await _apiService.driver.getVerification();
      _applyBackendVerification(verificationResp);
      return null;
    } on ApiException catch (error) {
      _actionError = error.message;
      return error.message;
    } catch (_) {
      const msg = 'Gagal mengirim dokumen ke server.';
      _actionError = msg;
      return msg;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<String?> submitFixtureDocumentBackend({
    required String documentType,
  }) async {
    if (!isLocalSimulation) return 'Sesi lingkungan lokal tidak ditemukan.';
    _isBusy = true;
    _actionError = null;
    notifyListeners();
    try {
      await _apiService.driver.submitFixtureDocument(
        documentType: documentType,
      );
      _applyBackendProfile(await _apiService.driver.getProfile());
      _applyBackendVerification(await _apiService.driver.getVerification());
      return null;
    } on ApiException catch (error) {
      _actionError = error.message;
      return error.message;
    } catch (_) {
      const message =
          'Berkas contoh tidak dapat dikirim. Periksa koneksi backend lokal.';
      _actionError = message;
      return message;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<String?> saveVehicleBackend({
    required String brandModel,
    required String plateNumber,
    required String stnkNumber,
    required DriverService type,
  }) async {
    if (!type.hasDriverFlow) return 'Layanan kendaraan harus Ojek atau Mobil.';
    if (!_hasBackendSession) {
      final ok = saveVehicle(
        brandModel: brandModel,
        plateNumber: plateNumber,
        type: type,
      );
      return ok ? null : 'Lengkapi dokumen terlebih dahulu.';
    }
    _isBusy = true;
    _actionError = null;
    notifyListeners();
    try {
      await _apiService.driver.createVehicle(
        serviceCode: type.code,
        vehicleType: type.vehicleTypeCode,
        brandModel: brandModel,
        plateNumber: plateNumber,
        stnkNumber: stnkNumber,
      );
      final vehicleRows = await _apiService.driver.listVehicles();
      _applyBackendVehicles(vehicleRows);
      return null;
    } on ApiException catch (error) {
      _actionError = error.message;
      return error.message;
    } catch (_) {
      const msg = 'Gagal menyimpan kendaraan ke server.';
      _actionError = msg;
      return msg;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<String?> setAvailabilityAsync(bool online) async {
    if (!_hasBackendSession) {
      return setOnlineDemo(online)
          ? null
          : 'Selesaikan onboarding untuk mengaktifkan status online.';
    }
    if (online && !canSetOnlineDemo) {
      return 'Akun harus terverifikasi (APPROVED) dan memiliki kendaraan.';
    }
    _isBusy = true;
    _actionError = null;
    notifyListeners();
    try {
      await _apiService.driver.updateAvailability(
        availabilityStatus: online ? 'ONLINE' : 'OFFLINE',
        vehicleId: activeVehicle?.id,
      );
      _isOnlineDemo = online;
      if (online) {
        await refreshBackendOffers(silent: true);
        _ensureOfferPolling();
      } else {
        _stopOfferPolling();
        _orders.removeWhere((item) => item.status == DriverOrderStatus.offered);
      }
      return null;
    } on ApiException catch (error) {
      _actionError = error.message;
      return error.message;
    } catch (_) {
      const msg = 'Gagal memperbarui status ketersediaan.';
      _actionError = msg;
      return msg;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<String?> selectVehicleAsync(String vehicleId) async {
    final vehicle = _vehicles.where((item) => item.id == vehicleId).firstOrNull;
    if (vehicle == null) return 'Kendaraan tidak ditemukan.';
    if (vehicle.id == activeVehicle?.id) return null;
    if (activeOrder != null) {
      return 'Selesaikan pesanan aktif sebelum mengganti kendaraan.';
    }
    if (_hasBackendSession) {
      _isBusy = true;
      _actionError = null;
      notifyListeners();
      try {
        await _apiService.driver.updateAvailability(
          availabilityStatus: _isOnlineDemo ? 'ONLINE' : 'OFFLINE',
          vehicleId: vehicle.id,
        );
      } on ApiException catch (error) {
        _actionError = error.message;
        return error.message;
      } catch (_) {
        const message = 'Kendaraan aktif gagal diperbarui.';
        _actionError = message;
        return message;
      } finally {
        _isBusy = false;
        notifyListeners();
      }
    }
    _selectedVehicleId = vehicle.id;
    notifyListeners();
    return null;
  }

  Future<String?> acceptOfferAsync(String id) async {
    if (!_hasBackendSession) {
      return acceptOffer(id) ? null : 'Penawaran tidak dapat diterima.';
    }
    final order = orderById(id);
    if (order == null || order.offerId == null) {
      return 'Data penawaran tidak ditemukan.';
    }
    _isBusy = true;
    _actionError = null;
    notifyListeners();
    try {
      await _apiService.orders.acceptOffer(
        orderId: order.id,
        offerId: order.offerId!,
      );
      _stopOfferPolling();
      final detail = await _apiService.orders.getOrderDetail(order.id);
      _upsertOrder(_mapOrderRow(detail));
      try {
        _applyBackendNotifications(
          await _apiService.notifications.listNotifications(limit: 50),
        );
      } catch (_) {}
      _orders.removeWhere((item) => item.status == DriverOrderStatus.offered);
      return null;
    } on ApiException catch (error) {
      _actionError = error.message;
      await refreshBackendOffers(silent: true);
      return error.message;
    } catch (_) {
      const msg = 'Gagal menerima pesanan.';
      _actionError = msg;
      return msg;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<String?> declineOfferAsync(String id, {String? reason}) async {
    if (!_hasBackendSession) {
      return declineOffer(id) ? null : 'Penawaran tidak dapat ditolak.';
    }
    final order = orderById(id);
    if (order == null || order.offerId == null) {
      return 'Data penawaran tidak ditemukan.';
    }
    _isBusy = true;
    _actionError = null;
    notifyListeners();
    try {
      await _apiService.orders.rejectOffer(
        orderId: order.id,
        offerId: order.offerId!,
        reason: reason,
      );
      _orders.removeWhere((item) => item.id == order.id);
      return null;
    } on ApiException catch (error) {
      _actionError = error.message;
      return error.message;
    } catch (_) {
      const msg = 'Gagal menolak penawaran.';
      _actionError = msg;
      return msg;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<String?> startPickupAsync(String id) async {
    if (!_hasBackendSession) return null;
    return _sendTripEvent(id, 'START_PICKUP');
  }

  Future<String?> markArrivedAsync(String id) async {
    if (!_hasBackendSession)
      return 'Status tiba hanya tersedia pada pesanan backend.';
    return _sendTripEvent(id, 'DRIVER_ARRIVED');
  }

  Future<String?> cancelOrderAsync(String id, String reason) async {
    if (!_hasBackendSession)
      return 'Pembatalan Driver memerlukan sesi backend.';
    final order = orderById(id);
    if (order == null) return 'Pesanan tidak ditemukan.';
    _isBusy = true;
    notifyListeners();
    try {
      final response = await _apiService.orders.cancelOrder(
        orderId: order.id,
        reason: reason,
        version: order.version,
      );
      final version = _toInt(response['version']) ?? order.version + 1;
      _upsertOrder(
        order.copyWith(
          status: DriverOrderStatus.cancelled,
          paymentStatus: DriverPaymentStatus.cancelled,
          version: version,
        ),
      );
      return null;
    } on ApiException catch (error) {
      _actionError = error.message;
      return error.message;
    } catch (_) {
      const message =
          'Pembatalan pesanan gagal. Periksa koneksi lalu coba lagi.';
      _actionError = message;
      return message;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<String?> startTripAsync(String id) async {
    if (!_hasBackendSession) {
      return startTrip(id) ? null : 'Perjalanan belum dapat dimulai.';
    }
    final order = orderById(id);
    if (order == null) return 'Pesanan tidak ditemukan.';
    if (order.status != DriverOrderStatus.arrived) {
      return 'Tandai Driver tiba di titik jemput sebelum memulai perjalanan.';
    }
    return _sendTripEvent(id, 'START_TRIP');
  }

  Future<String?> pickUpPackageAsync(String id) =>
      _sendTripEvent(id, 'PICKUP_PACKAGE');

  Future<String?> startServiceDeliveryAsync(String id) =>
      _sendTripEvent(id, 'START_DELIVERY');

  Future<String?> completeServiceDeliveryAsync(String id) async {
    final err = await _sendTripEvent(id, 'COMPLETE_DELIVERY');
    if (err == null) await refreshBackendDashboard();
    return err;
  }

  Future<String?> completeTripAsync(String id) async {
    if (!_hasBackendSession) {
      return completeTrip(id) ? null : 'Perjalanan belum dapat diselesaikan.';
    }
    final err = await _sendTripEvent(id, 'COMPLETE_TRIP');
    if (err == null) {
      await refreshBackendDashboard();
    }
    return err;
  }

  Future<String?> confirmCashPaymentAsync(String id) async {
    if (!_hasBackendSession)
      return 'Konfirmasi pembayaran memerlukan sesi backend.';
    final order = orderById(id);
    if (order == null) return 'Pesanan tidak ditemukan.';
    if (order.status != DriverOrderStatus.completed &&
        order.status != DriverOrderStatus.delivered) {
      return 'Pembayaran dicatat setelah perjalanan selesai.';
    }
    if (order.amount == null) return 'Nominal belum tersedia dari backend.';
    if (order.paymentStatus == DriverPaymentStatus.paid) return null;

    _isBusy = true;
    _actionError = null;
    notifyListeners();
    try {
      await _apiService.orders.confirmCashPayment(order.id);
      _upsertOrder(order.copyWith(paymentStatus: DriverPaymentStatus.paid));
      return null;
    } on ApiException catch (error) {
      _actionError = error.message;
      return error.message;
    } catch (_) {
      return 'Gagal mencatat pembayaran Tunai.';
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<Map<String, Object?>> getOrderRating(String orderId) =>
      _apiService.orders.getRating(orderId);

  Future<Map<String, Object?>> submitOrderRating({
    required String orderId,
    required int rating,
  }) => _apiService.orders.submitRating(orderId: orderId, rating: rating);

  Future<String?> _sendTripEvent(String id, String event) async {
    final order = orderById(id);
    if (order == null) return 'Pesanan tidak ditemukan.';
    _isBusy = true;
    _actionError = null;
    notifyListeners();
    try {
      final resp = await _apiService.orders.recordTripEvent(
        orderId: order.id,
        event: event,
        version: order.version,
      );
      final nextStatus = DriverOrderStatusX.fromCode(
        resp['status']?.toString(),
      );
      final nextVersion = _toInt(resp['version']) ?? (order.version + 1);
      final backendStatus = resp['status']?.toString();
      _upsertOrder(
        order.copyWith(
          status: nextStatus,
          backendStatus: backendStatus,
          version: nextVersion,
        ),
      );
      return null;
    } on ApiException catch (error) {
      _actionError = error.message;
      return error.message;
    } catch (_) {
      const msg = 'Gagal memperbarui status perjalanan.';
      _actionError = msg;
      return msg;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<String?> sendLocationAsync({
    required double lat,
    required double lng,
    double? accuracy,
    double? heading,
    String? orderId,
  }) async {
    if (!_hasBackendSession) return 'Lokasi hanya aktif pada sesi database.';
    try {
      await _apiService.driver.updateLocation(
        lat: lat,
        lng: lng,
        accuracy: accuracy,
        heading: heading,
        orderId: orderId,
      );
      return null;
    } on ApiException catch (error) {
      final requestId = error.requestId;
      return requestId == null || requestId.isEmpty
          ? error.message
          : '${error.message} (ID permintaan: $requestId)';
    } catch (_) {
      return 'Gagal mengirim koordinat ke server.';
    }
  }

  Future<List<Map<String, Object?>>> loadOrderMessages(String orderId) async {
    if (!_hasBackendSession) return const [];
    return _apiService.orders.listMessages(orderId);
  }

  Future<String?> sendOrderMessage({
    required String orderId,
    required String body,
  }) async {
    if (!_hasBackendSession)
      return 'Chat hanya tersedia pada pesanan aktif backend.';
    if (body.trim().isEmpty) return 'Tulis pesan terlebih dahulu.';
    try {
      await _apiService.orders.sendMessage(orderId: orderId, body: body);
      return null;
    } on ApiException catch (error) {
      return error.message;
    } catch (_) {
      return 'Pesan gagal dikirim. Periksa koneksi lalu coba lagi.';
    }
  }

  Future<String?> submitSupportComplaint({
    required String category,
    required String description,
    String? orderId,
  }) async {
    if (!_hasBackendSession)
      return 'Sesi backend diperlukan untuk mengirim pengaduan.';
    try {
      await _apiService.driver.submitComplaint(
        category: category,
        description: description,
        orderId: orderId,
      );
      return null;
    } on ApiException catch (error) {
      return error.message;
    } catch (_) {
      return 'Pengaduan gagal dikirim. Periksa koneksi lalu coba lagi.';
    }
  }

  Future<void> loadSupportComplaints() async {
    if (!_hasBackendSession) return;
    try {
      _supportComplaints = await _apiService.driver.listComplaints();
      notifyListeners();
    } on ApiException catch (error) {
      _actionError = error.message;
      notifyListeners();
    } catch (_) {
      _actionError = 'Riwayat keluhan gagal dimuat.';
      notifyListeners();
    }
  }

  Future<String?> recordSosBackend() async {
    if (!_hasBackendSession)
      return 'Sesi backend diperlukan untuk mencatat SOS.';
    try {
      await _apiService.driver.createSosEvent(orderId: activeOrder?.id);
      return null;
    } on ApiException catch (error) {
      return error.message;
    } catch (_) {
      return 'SOS gagal dicatat. Periksa koneksi lalu coba lagi.';
    }
  }

  Future<void> markNotificationReadAsync(String id) async {
    markNotificationRead(id);
    if (!_hasBackendSession) return;
    try {
      await _apiService.notifications.markRead(id);
    } catch (_) {
      // Keep local read mark; next refresh reconciles.
    }
  }

  // -------------------------------------------------------------------------
  // Local DEMO session & helpers (kept for offline testing)
  // -------------------------------------------------------------------------

  bool authenticateDemo({
    required String loginId,
    required String password,
    DriverService vehicleType = DriverService.ojek,
  }) {
    if (loginId.trim().toUpperCase() != demoLoginId ||
        password != demoLoginPassword) {
      return false;
    }
    loginDemo(name: demoName, vehicleType: vehicleType);
    return true;
  }

  void loginDemo({
    required String name,
    DriverService vehicleType = DriverService.ojek,
  }) {
    _clearSessionData();
    _apiService.setAccessToken(null);
    _hasBackendSession = false;
    _profile = DriverProfile(
      id: 'driver-demo',
      name: name.trim().isEmpty ? 'Mitra Driver Demo' : name.trim(),
      phone: demoContact,
      email: demoEmail,
      isDemo: true,
    );
    _isAuthenticated = true;
    _verificationStatus = DriverVerificationStatus.approved;
    _documents.updateAll((key, _) => DriverDocumentStatus.pending);
    _vehicles.add(
      DriverVehicle(
        id: 'vehicle-demo-001',
        type: vehicleType,
        brandModel: vehicleType == DriverService.ojek
            ? 'Motor Demo'
            : 'Mobil Demo',
        plateNumber: vehicleType == DriverService.ojek
            ? 'B DEMO 01'
            : 'B DEMO 02',
      ),
    );
    _addNotification(
      'Akun demo siap digunakan',
      'Status kesiapan dan kendaraan hanya simulasi lokal.',
      category: DriverDemoNotificationCategory.account,
    );
    notifyListeners();
  }

  @visibleForTesting
  void seedDemoOfferFixtures() {
    _orders
      ..clear()
      ..addAll(_repository.createOffers());
    notifyListeners();
  }

  String? publishDemoOfferForActiveVehicle() {
    final vehicle = activeVehicle;
    if (!isOnlineDemo ||
        !canSetOnlineDemo ||
        vehicle == null ||
        !vehicle.type.hasDriverFlow ||
        activeOrder != null) {
      return null;
    }

    final existing = offers.where((order) => order.service == vehicle.type);
    if (existing.isNotEmpty) return existing.first.id;

    final serviceCode = vehicle.type.code.toLowerCase();
    final order = _repository.createOffer(
      id: 'demo-$serviceCode-local-${++_offerSequence}',
      service: vehicle.type,
    );
    _orders.add(order);
    notifyListeners();
    return order.id;
  }

  void beginRegistration({required String name}) {
    _clearSessionData();
    _profile = DriverProfile(
      id: 'driver-registration-demo',
      name: name.trim(),
      phone: demoContact,
      email: demoEmail,
      isDemo: true,
    );
    notifyListeners();
  }

  bool updateDemoProfile({required String name}) {
    final current = _profile;
    final value = name.trim();
    if (!_isAuthenticated || current == null || value.length < 2) return false;
    _profile = current.copyWith(name: value);
    if (_verificationStatus != DriverVerificationStatus.approved) {
      _verificationStatus = DriverVerificationStatus.notSubmitted;
    }
    notifyListeners();
    return true;
  }

  bool verifyDemoOtp(String code) {
    if (_profile == null || code != demoOtpCode) return false;
    _isAuthenticated = true;
    _verificationStatus = DriverVerificationStatus.notSubmitted;
    _addNotification(
      'Akun demo terverifikasi',
      'Kode OTP DEMO diterima secara lokal.',
      category: DriverDemoNotificationCategory.account,
    );
    notifyListeners();
    return true;
  }

  void setDocumentStatusDemo(String document, DriverDocumentStatus status) {
    if (!_isAuthenticated || !_documents.containsKey(document)) return;
    _documents[document] = status;
    if (_documents.values.any(
      (value) => value == DriverDocumentStatus.changesRequested,
    )) {
      _verificationStatus = DriverVerificationStatus.rejected;
    } else if (documentsSubmitted && _vehicles.isNotEmpty) {
      _verificationStatus = DriverVerificationStatus.pending;
    } else if (_verificationStatus != DriverVerificationStatus.approved) {
      _verificationStatus = DriverVerificationStatus.notSubmitted;
    }
    notifyListeners();
  }

  bool saveVehicle({
    required String brandModel,
    required String plateNumber,
    required DriverService type,
  }) {
    if (brandModel.trim().isEmpty ||
        plateNumber.trim().isEmpty ||
        !type.hasDriverFlow ||
        !_isAuthenticated ||
        _profile == null ||
        !documentsSubmitted) {
      return false;
    }
    _vehicles
      ..clear()
      ..add(
        DriverVehicle(
          id: 'vehicle-registration-demo',
          type: type,
          brandModel: brandModel.trim(),
          plateNumber: plateNumber.trim().toUpperCase(),
        ),
      );
    _verificationStatus = DriverVerificationStatus.pending;
    _addNotification(
      'Data kendaraan disimpan',
      'Data lokal menunggu pemeriksaan DEMO.',
      category: DriverDemoNotificationCategory.account,
    );
    notifyListeners();
    return true;
  }

  bool submitDocumentsForVerification() {
    if (!_isAuthenticated || !documentsSubmitted) return false;
    _verificationStatus = DriverVerificationStatus.pending;
    _addNotification(
      'Status dokumen DEMO diperbarui',
      'Status lokal berubah; tidak ada dokumen yang dikirim.',
      category: DriverDemoNotificationCategory.account,
    );
    notifyListeners();
    return true;
  }

  bool setOnlineDemo(bool value) {
    if (value && !canSetOnlineDemo) return false;
    _isOnlineDemo = value;
    notifyListeners();
    return true;
  }

  bool acceptOffer(String id) {
    final index = _orders.indexWhere((item) => item.id == id);
    if (!_isAuthenticated ||
        !_isOnlineDemo ||
        index < 0 ||
        _orders[index].status != DriverOrderStatus.offered ||
        !_orders[index].service.hasDriverFlow ||
        _orders[index].service != activeVehicle?.type ||
        activeOrder != null) {
      return false;
    }
    _orders[index] = _orders[index].copyWith(status: DriverOrderStatus.enRoute);
    _addNotification(
      'Order diterima (Demo)',
      'Status penjemputan diperbarui secara lokal.',
      orderId: id,
      category: DriverDemoNotificationCategory.order,
    );
    notifyListeners();
    return true;
  }

  bool declineOffer(String id) {
    final index = _orders.indexWhere((item) => item.id == id);
    if (!_isAuthenticated ||
        !_isOnlineDemo ||
        index < 0 ||
        _orders[index].status != DriverOrderStatus.offered ||
        _orders[index].service != activeVehicle?.type ||
        !_orders[index].service.hasDriverFlow ||
        activeOrder != null) {
      return false;
    }
    _orders[index] = _orders[index].copyWith(
      status: DriverOrderStatus.declined,
    );
    notifyListeners();
    return true;
  }

  bool startTrip(String id) {
    final index = _orders.indexWhere((item) => item.id == id);
    if (!_isAuthenticated ||
        activeOrder?.id != id ||
        index < 0 ||
        _orders[index].status != DriverOrderStatus.enRoute) {
      return false;
    }
    _orders[index] = _orders[index].copyWith(status: DriverOrderStatus.inTrip);
    _addNotification(
      'Perjalanan dimulai (Demo)',
      'Tidak ada GPS atau tracking perangkat yang berjalan.',
      orderId: id,
      category: DriverDemoNotificationCategory.order,
    );
    notifyListeners();
    return true;
  }

  bool completeTrip(String id) {
    final index = _orders.indexWhere((item) => item.id == id);
    if (!_isAuthenticated ||
        activeOrder?.id != id ||
        index < 0 ||
        _orders[index].status != DriverOrderStatus.inTrip ||
        !_orders[index].service.hasDriverFlow) {
      return false;
    }
    _orders[index] = _orders[index].copyWith(
      status: DriverOrderStatus.completed,
    );
    _addNotification(
      'Layanan selesai (Demo)',
      'Status pembayaran tetap belum dikonfirmasi.',
      orderId: id,
      category: DriverDemoNotificationCategory.order,
    );
    notifyListeners();
    return true;
  }

  void markNotificationRead(String id) {
    final index = _notifications.indexWhere((item) => item.id == id);
    if (index < 0 || _notifications[index].isRead) return;
    _notifications[index] = _notifications[index].markRead();
    notifyListeners();
  }

  void recordDemoSos() {
    _addNotification(
      'SOS DEMO dicatat lokal',
      'Tidak ada panggilan atau pesan darurat yang dikirim.',
      category: DriverDemoNotificationCategory.safety,
    );
    notifyListeners();
  }

  bool addDemoHelpNote({
    required DriverDemoHelpCategory category,
    required String message,
  }) {
    final value = message.trim();
    if (!_isAuthenticated || value.length < 10 || value.length > 300) {
      return false;
    }
    _demoHelpNotes.insert(
      0,
      DriverDemoHelpNote(
        id: 'demo-help-${++_helpNoteSequence}',
        category: category,
        message: value,
        createdAt: _repository.now(),
      ),
    );
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _stopOfferPolling();
    if (_hasBackendSession) {
      await PushNotificationService.instance.unregisterSignedInDriver();
      await _apiService.auth.logout();
    }
    resetDemoSession();
  }

  void resetDemoSession() {
    _stopOfferPolling();
    _clearSessionData();
    _apiService.setAccessToken(null);
    _hasBackendSession = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _stopOfferPolling();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Mapping & polling helpers
  // -------------------------------------------------------------------------

  void _ensureOfferPolling() {
    if (_offerPollTimer != null) return;
    _offerPollTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (_hasBackendSession && _isOnlineDemo && activeOrder == null) {
        refreshBackendOffers().then((_) => notifyListeners());
      }
    });
  }

  void _stopOfferPolling() {
    _offerPollTimer?.cancel();
    _offerPollTimer = null;
  }

  void _applyBackendProfile(Map<String, Object?> resp) {
    final driverMap = resp['driver'];
    final driverObj = driverMap is Map<String, Object?>
        ? driverMap
        : const <String, Object?>{};
    _profile = DriverProfile(
      id: resp['public_id']?.toString() ?? _profile?.id ?? '',
      name: resp['name']?.toString() ?? _profile?.name ?? 'Driver',
      phone: resp['phone']?.toString() ?? _profile?.phone ?? '',
      email: resp['email']?.toString() ?? _profile?.email ?? '',
      isDemo: false,
    );
    _verificationStatus = _parseVerificationStatus(
      driverObj['verification_status']?.toString(),
    );
    _isOnlineDemo =
        driverObj['availability_status']?.toString().toUpperCase() == 'ONLINE';
  }

  void _applyBackendVerification(Map<String, Object?> resp) {
    final rawStatus = resp['verificationStatus']?.toString();
    if (rawStatus != null && rawStatus.isNotEmpty) {
      _verificationStatus = _parseVerificationStatus(rawStatus);
    }
    _documents.updateAll((key, _) => DriverDocumentStatus.incomplete);
    _documentNotes.clear();
    final docs = resp['documents'];
    if (docs is List) {
      for (final item in docs.whereType<Map<String, Object?>>()) {
        final type = item['documentType']?.toString();
        if (type != null && _documents.containsKey(type)) {
          _documents[type] = _parseDocumentStatus(item['status']?.toString());
          _documentNotes[type] = item['reviewNote']?.toString();
        }
      }
    }
  }

  void _applyBackendVehicles(List<Map<String, Object?>> rows) {
    _vehicles
      ..clear()
      ..addAll(
        rows.map(
          (row) => DriverVehicle(
            id: row['id']?.toString() ?? '',
            type: DriverServiceX.fromVehicleType(
              row['vehicleType']?.toString(),
            ),
            brandModel: row['brandModel']?.toString() ?? '-',
            plateNumber: row['plateNumber']?.toString() ?? '-',
            stnkNumber: row['stnkNumber']?.toString() ?? '',
            isPrimary: row['isPrimary'] == true,
          ),
        ),
      );
    if (_vehicles.every((vehicle) => vehicle.id != _selectedVehicleId)) {
      _selectedVehicleId =
          _vehicles.where((vehicle) => vehicle.isPrimary).firstOrNull?.id ??
          _vehicles.firstOrNull?.id;
    }
  }

  void _applyBackendOrders(List<Map<String, Object?>> rows) {
    final existingOffers = offers.toList(growable: false);
    _orders
      ..clear()
      ..addAll(rows.map(_mapOrderRow));
    for (final offer in existingOffers) {
      if (_orders.every((o) => o.id != offer.id)) {
        _orders.add(offer);
      }
    }
  }

  void _applyBackendEarnings(List<Map<String, Object?>> rows) {
    _earnings
      ..clear()
      ..addAll(
        rows.map(
          (row) => DriverEarningEntry(
            id: row['id']?.toString() ?? '',
            orderId: row['orderId']?.toString() ?? '',
            publicId:
                row['publicId']?.toString() ?? row['orderId']?.toString() ?? '',
            service: DriverServiceX.fromCode(row['serviceCode']?.toString()),
            status: row['status']?.toString() ?? 'PENDING_RULE',
            amount: _toDouble(row['amount']),
            createdAt:
                DateTime.tryParse(row['createdAt']?.toString() ?? '') ??
                DateTime.now(),
          ),
        ),
      );
  }

  void _applyBackendNotifications(List<Map<String, Object?>> rows) {
    _notifications
      ..clear()
      ..addAll(
        rows.map((row) {
          final payload = row['payload'];
          final payloadMap = payload is Map<String, Object?>
              ? payload
              : const <String, Object?>{};
          return DriverDemoNotification(
            id: row['id']?.toString() ?? '',
            title: row['title']?.toString() ?? 'Notifikasi',
            message: row['body']?.toString() ?? '',
            createdAt:
                DateTime.tryParse(row['createdAt']?.toString() ?? '') ??
                DateTime.now(),
            category: DriverDemoNotificationCategoryX.fromType(
              row['type']?.toString(),
            ),
            orderId: payloadMap['orderId']?.toString(),
            isRead: row['isRead'] == true,
          );
        }),
      );
  }

  DriverOrder _mapOfferRow(Map<String, Object?> row) {
    final pickup = row['pickup'] as Map<String, Object?>?;
    final dropoff = row['dropoff'] as Map<String, Object?>?;
    final serviceDetails = row['serviceDetails'] is Map
        ? Map<String, Object?>.from(row['serviceDetails'] as Map)
        : const <String, Object?>{};
    final items = serviceDetails['items'];
    final itemSummary = items is List
        ? items
              .whereType<Map>()
              .map(
                (item) =>
                    '${item['name'] ?? 'Item'} × ${item['quantity'] ?? 1}',
              )
              .join(', ')
        : null;
    final pLat = _toDouble(pickup?['latitude']);
    final pLng = _toDouble(pickup?['longitude']);
    final dLat = _toDouble(dropoff?['latitude']);
    final dLng = _toDouble(dropoff?['longitude']);
    return DriverOrder(
      id: row['orderId']?.toString() ?? row['id']?.toString() ?? '',
      publicId: row['publicId']?.toString(),
      offerId: row['offerId']?.toString(),
      version: _toInt(row['version']) ?? 1,
      service: DriverServiceX.fromCode(row['serviceCode']?.toString()),
      pickupAddress: _formatCoords(pLat, pLng, fallback: 'Titik jemput'),
      destinationAddress: _formatCoords(dLat, dLng, fallback: 'Titik tujuan'),
      pickupLat: pLat,
      pickupLng: pLng,
      dropoffLat: dLat,
      dropoffLng: dLng,
      encodedPolyline: _polylineFromSnapshot(row['fareSnapshot']),
      createdAt:
          DateTime.tryParse(row['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      status: DriverOrderStatus.offered,
      backendStatus: 'CREATED',
      customerName: row['customerName']?.toString() ?? 'Pelanggan',
      note: row['note']?.toString(),
      merchantName: serviceDetails['merchantName']?.toString(),
      itemSummary: itemSummary,
      packageDescription: serviceDetails['itemDescription']?.toString(),
      recipientName: serviceDetails['recipientName']?.toString(),
      isDemo: false,
    );
  }

  DriverOrder _mapOrderRow(Map<String, Object?> row) {
    final pickup = row['pickup'] as Map<String, Object?>?;
    final dropoff = row['dropoff'] as Map<String, Object?>?;
    final pLat = _toDouble(pickup?['latitude']);
    final pLng = _toDouble(pickup?['longitude']);
    final dLat = _toDouble(dropoff?['latitude']);
    final dLng = _toDouble(dropoff?['longitude']);
    final serviceDetails = row['serviceDetails'] is Map
        ? Map<String, Object?>.from(row['serviceDetails'] as Map)
        : const <String, Object?>{};
    final items = serviceDetails['items'];
    final itemSummary = items is List
        ? items
              .whereType<Map>()
              .map(
                (item) =>
                    '${item['name'] ?? 'Item'} × ${item['quantity'] ?? 1}',
              )
              .join(', ')
        : null;
    return DriverOrder(
      id: row['id']?.toString() ?? '',
      publicId: row['publicId']?.toString(),
      version: _toInt(row['version']) ?? 1,
      service: DriverServiceX.fromCode(row['serviceCode']?.toString()),
      pickupAddress: _formatCoords(pLat, pLng, fallback: 'Titik jemput'),
      destinationAddress: _formatCoords(dLat, dLng, fallback: 'Titik tujuan'),
      pickupLat: pLat,
      pickupLng: pLng,
      dropoffLat: dLat,
      dropoffLng: dLng,
      encodedPolyline: _polylineFromSnapshot(row['fareSnapshot']),
      createdAt:
          DateTime.tryParse(row['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      status: DriverOrderStatusX.fromCode(row['status']?.toString()),
      backendStatus: row['status']?.toString(),
      paymentStatus: DriverPaymentStatusX.fromCode(
        row['paymentStatus']?.toString(),
      ),
      paymentMethod: row['paymentMethod']?.toString() ?? 'CASH',
      amount: _toDouble(row['amount']),
      customerName: row['customerName']?.toString() ?? 'Pelanggan',
      note: row['note']?.toString(),
      merchantName: serviceDetails['merchantName']?.toString(),
      itemSummary: itemSummary,
      packageDescription: serviceDetails['itemDescription']?.toString(),
      recipientName: serviceDetails['recipientName']?.toString(),
      isDemo: false,
    );
  }

  void _upsertOrder(DriverOrder order) {
    final idx = _orders.indexWhere((item) => item.id == order.id);
    if (idx >= 0) {
      _orders[idx] = order;
    } else {
      _orders.insert(0, order);
    }
  }

  String? _polylineFromSnapshot(Object? value) {
    if (value is! Map<String, Object?>) return null;
    final encoded = value['encodedPolyline']?.toString();
    return encoded == null || encoded.isEmpty ? null : encoded;
  }

  DriverVerificationStatus _parseVerificationStatus(String? status) =>
      switch (status?.toUpperCase()) {
        'APPROVED' => DriverVerificationStatus.approved,
        'REJECTED' => DriverVerificationStatus.rejected,
        'PENDING' || 'UNDER_REVIEW' => DriverVerificationStatus.pending,
        _ => DriverVerificationStatus.notSubmitted,
      };

  DriverDocumentStatus _parseDocumentStatus(String? status) => switch (status
      ?.toUpperCase()) {
    'APPROVED' => DriverDocumentStatus.approved,
    'REJECTED' || 'CHANGES_REQUESTED' => DriverDocumentStatus.changesRequested,
    'PENDING' => DriverDocumentStatus.pending,
    _ => DriverDocumentStatus.incomplete,
  };

  static double? _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static String _formatCoords(
    double? lat,
    double? lng, {
    required String fallback,
  }) {
    if (lat == null || lng == null) return fallback;
    return '$fallback (${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)})';
  }

  void _addNotification(
    String title,
    String message, {
    String? orderId,
    DriverDemoNotificationCategory category =
        DriverDemoNotificationCategory.system,
  }) {
    _notifications.insert(
      0,
      DriverDemoNotification(
        id: 'driver-notice-${++_sequence}',
        title: title,
        message: message,
        createdAt: _repository.now(),
        category: category,
        orderId: orderId,
      ),
    );
  }

  void _clearSessionData() {
    _profile = null;
    _verificationStatus = DriverVerificationStatus.notSubmitted;
    _vehicles.clear();
    _documents.updateAll((key, _) => DriverDocumentStatus.incomplete);
    _documentNotes.clear();
    _orders.clear();
    _earnings.clear();
    _notifications.clear();
    _demoHelpNotes.clear();
    _supportComplaints = const [];
    _award = null;
    _isAuthenticated = false;
    _isOnlineDemo = false;
    _isSyncing = false;
    _isBusy = false;
    _syncError = null;
    _actionError = null;
    _sequence = 0;
    _helpNoteSequence = 0;
  }
}
