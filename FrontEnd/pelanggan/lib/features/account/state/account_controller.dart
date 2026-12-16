import 'package:flutter/foundation.dart';

import '../data/demo_account_repository.dart';
import '../models/account_models.dart';

/// App-level local state for Akun, alamat/favorit, pengaturan, pengaduan, and
/// notifikasi. Everything lives in memory and is explicitly DEMO.
class CustomerAccountController extends ChangeNotifier {
  CustomerAccountController({DemoAccountRepository? repository})
    : _repository = repository ?? LocalDemoAccountRepository(),
      _addresses = <SavedAddress>[],
      _notifications = <CustomerNotification>[],
      _complaints = <CustomerComplaint>[] {
    _addresses.addAll(_repository.initialAddresses());
    _notifications.addAll(_repository.initialNotifications());
    _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  final DemoAccountRepository _repository;
  final List<SavedAddress> _addresses;
  final List<CustomerNotification> _notifications;
  final List<CustomerComplaint> _complaints;

  AccountPreferences _preferences = const AccountPreferences();
  String? _error;
  String? _lastActionMessage;

  List<SavedAddress> get addresses =>
      List<SavedAddress>.unmodifiable(_addresses);

  List<SavedAddress> get favoriteAddresses => List<SavedAddress>.unmodifiable(
    _addresses.where((address) => address.isFavorite),
  );

  List<CustomerNotification> get notifications =>
      List<CustomerNotification>.unmodifiable(_notifications);

  List<CustomerComplaint> get complaints =>
      List<CustomerComplaint>.unmodifiable(_complaints);

  AccountPreferences get preferences => _preferences;
  String? get error => _error;
  String? get lastActionMessage => _lastActionMessage;

  int get unreadNotificationCount =>
      _notifications.where((notification) => !notification.isRead).length;

  SavedAddress? findAddress(String id) {
    for (final address in _addresses) {
      if (address.id == id) return address;
    }
    return null;
  }

  bool addAddress({
    required String label,
    required String address,
    bool isFavorite = false,
  }) {
    final validationError =
        AccountValidation.addressLabel(label) ??
        AccountValidation.address(address);
    if (validationError != null) {
      _error = validationError;
      notifyListeners();
      return false;
    }

    _addresses.add(
      SavedAddress(
        id: _repository.nextAddressId(),
        label: label.trim(),
        address: address.trim(),
        isFavorite: isFavorite,
      ),
    );
    _error = null;
    _lastActionMessage = 'Alamat demo ditambahkan.';
    notifyListeners();
    return true;
  }

  bool updateAddress(
    String id, {
    required String label,
    required String address,
    required bool isFavorite,
  }) {
    final index = _addresses.indexWhere((item) => item.id == id);
    if (index == -1) return false;

    final validationError =
        AccountValidation.addressLabel(label) ??
        AccountValidation.address(address);
    if (validationError != null) {
      _error = validationError;
      notifyListeners();
      return false;
    }

    _addresses[index] = _addresses[index].copyWith(
      label: label.trim(),
      address: address.trim(),
      isFavorite: isFavorite,
    );
    _error = null;
    _lastActionMessage = 'Alamat demo diperbarui.';
    notifyListeners();
    return true;
  }

  bool removeAddress(String id) {
    final index = _addresses.indexWhere((item) => item.id == id);
    if (index == -1) return false;
    _addresses.removeAt(index);
    _error = null;
    _lastActionMessage = 'Alamat demo dihapus.';
    notifyListeners();
    return true;
  }

  bool toggleFavorite(String id) {
    final index = _addresses.indexWhere((item) => item.id == id);
    if (index == -1) return false;
    final current = _addresses[index];
    _addresses[index] = current.copyWith(isFavorite: !current.isFavorite);
    _lastActionMessage = _addresses[index].isFavorite
        ? '${current.label} ditandai sebagai tujuan favorit (Demo).'
        : '${current.label} dihapus dari tujuan favorit (Demo).';
    notifyListeners();
    return true;
  }

  bool submitComplaint({
    String? orderId,
    required ComplaintCategory category,
    required String message,
  }) {
    final validationError = AccountValidation.complaintMessage(message);
    if (validationError != null) {
      _error = validationError;
      notifyListeners();
      return false;
    }

    final complaint = CustomerComplaint(
      id: _repository.nextComplaintId(),
      category: category,
      message: message.trim(),
      status: ComplaintStatus.received,
      createdAt: _repository.now(),
      orderId: orderId,
    );
    _complaints.insert(0, complaint);
    _error = null;
    _lastActionMessage =
        'Pengaduan demo dikirim dengan status awal '
        '"${complaint.status.label}". SLA dan kanal resmi belum ditetapkan.';
    if (_preferences.complaintUpdates) {
      _addNotification(
        category: NotificationCategory.complaint,
        title: 'Pengaduan demo diterima',
        message:
            '${complaint.id} tercatat di perangkat ini. '
            'Status awal: ${complaint.status.label}.',
      );
    }
    notifyListeners();
    return true;
  }

  bool advanceComplaint(String id) {
    final index = _complaints.indexWhere((item) => item.id == id);
    if (index == -1) return false;
    final current = _complaints[index];
    final next = current.status.next;
    if (next == null) return false;

    _complaints[index] = current.copyWith(status: next);
    _lastActionMessage =
        'Status pengaduan demo diperbarui menjadi '
        '"${next.label}". Simulasi ini bukan SLA resmi.';
    if (_preferences.complaintUpdates) {
      _addNotification(
        category: NotificationCategory.complaint,
        title: 'Status pengaduan demo',
        message: '${current.id} sekarang ${next.label}.',
      );
    }
    notifyListeners();
    return true;
  }

  void markNotificationRead(String id) {
    final index = _notifications.indexWhere((item) => item.id == id);
    if (index == -1 || _notifications[index].isRead) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    if (unreadNotificationCount == 0) return;
    for (var index = 0; index < _notifications.length; index++) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void setOrderUpdates(bool value) {
    _preferences = _preferences.copyWith(orderUpdates: value);
    notifyListeners();
  }

  void setPromoUpdates(bool value) {
    _preferences = _preferences.copyWith(promoUpdates: value);
    notifyListeners();
  }

  void setComplaintUpdates(bool value) {
    _preferences = _preferences.copyWith(complaintUpdates: value);
    notifyListeners();
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  void clearLastActionMessage() {
    if (_lastActionMessage == null) return;
    _lastActionMessage = null;
    notifyListeners();
  }

  void _addNotification({
    required NotificationCategory category,
    required String title,
    required String message,
  }) {
    _notifications.insert(
      0,
      CustomerNotification(
        id: _repository.nextNotificationId(),
        category: category,
        title: title,
        message: message,
        createdAt: _repository.now(),
      ),
    );
  }

  void resetDemoAccount() {
    _addresses.clear();
    _notifications.clear();
    _complaints.clear();
    _preferences = const AccountPreferences();
    _error = null;
    _lastActionMessage = null;
    notifyListeners();
  }
}
