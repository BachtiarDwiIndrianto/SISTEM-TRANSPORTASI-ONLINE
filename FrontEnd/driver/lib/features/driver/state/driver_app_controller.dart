import 'package:flutter/foundation.dart';

import '../data/driver_demo_repository.dart';
import '../models/driver_models.dart';

class DriverAppController extends ChangeNotifier {
  DriverAppController() : _repository = const LocalDriverDemoRepository();

  final LocalDriverDemoRepository _repository;
  DriverProfile? _profile;
  DriverVerificationStatus _verificationStatus =
      DriverVerificationStatus.notSubmitted;
  final List<DriverVehicle> _vehicles = [];
  final Map<String, DriverDocumentStatus> _documents = {
    'KTP': DriverDocumentStatus.incomplete,
    'SIM': DriverDocumentStatus.incomplete,
    'STNK': DriverDocumentStatus.incomplete,
  };
  final List<DriverOrder> _orders = [];
  final List<DriverDemoNotification> _notifications = [];
  final List<DriverDemoHelpNote> _demoHelpNotes = [];
  bool _isAuthenticated = false;
  bool _isOnlineDemo = false;
  int _sequence = 0;
  int _offerSequence = 0;
  int _helpNoteSequence = 0;

  bool get isAuthenticated => _isAuthenticated;
  bool get isOnlineDemo => _isOnlineDemo;
  DriverProfile? get profile => _profile;
  DriverVerificationStatus get verificationStatus => _verificationStatus;
  List<DriverVehicle> get vehicles => List.unmodifiable(_vehicles);
  Map<String, DriverDocumentStatus> get documents =>
      Map.unmodifiable(_documents);
  bool get documentsSubmitted => _documents.values.every(
    (status) => status == DriverDocumentStatus.pending,
  );
  bool get canSetOnlineDemo =>
      _isAuthenticated &&
      _verificationStatus == DriverVerificationStatus.approved &&
      _vehicles.isNotEmpty;
  List<DriverOrder> get orders => List.unmodifiable(_orders);
  List<DriverDemoNotification> get notifications =>
      List.unmodifiable(_notifications);
  List<DriverDemoHelpNote> get demoHelpNotes =>
      List.unmodifiable(_demoHelpNotes);
  int get unreadNotificationCount =>
      _notifications.where((item) => !item.isRead).length;
  DriverVehicle? get activeVehicle =>
      _vehicles.isEmpty ? null : _vehicles.first;
  DriverOrder? get activeOrder => _orders
      .where(
        (item) =>
            item.status == DriverOrderStatus.enRoute ||
            item.status == DriverOrderStatus.inTrip,
      )
      .firstOrNull;
  List<DriverOrder> get offers => _orders
      .where((item) => item.status == DriverOrderStatus.offered)
      .toList(growable: false);
  List<DriverOrder> get history => _orders
      .where((item) => item.status == DriverOrderStatus.completed)
      .toList(growable: false);

  DriverOrder? orderById(String id) {
    for (final order in _orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  static const String demoLoginId = 'DRIVER-DEMO-01';
  static const String demoLoginPassword = 'demo1234';
  static const String demoOtpCode = '123456';
  static const String demoName = 'Nara Demo';
  static const String demoEmail = 'driver.demo@example.invalid';
  static const String demoContact = 'Tidak dikumpulkan (DEMO)';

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
    _profile = DriverProfile(
      id: 'driver-demo',
      name: name.trim().isEmpty ? 'Mitra Driver Demo' : name.trim(),
      phone: demoContact,
      email: demoEmail,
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

  void resetDemoSession() {
    _clearSessionData();
    notifyListeners();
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
    _orders.clear();
    _notifications.clear();
    _demoHelpNotes.clear();
    _isAuthenticated = false;
    _isOnlineDemo = false;
    _sequence = 0;
    _helpNoteSequence = 0;
  }
}
