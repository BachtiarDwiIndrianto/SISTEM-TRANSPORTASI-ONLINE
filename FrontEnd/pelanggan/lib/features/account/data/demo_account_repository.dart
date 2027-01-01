import '../models/account_models.dart';

/// Contract for local-only account data. No profile API, address service, push
/// provider, or complaint backend is contacted.
abstract class DemoAccountRepository {
  List<SavedAddress> initialAddresses();

  List<CustomerNotification> initialNotifications();

  String nextAddressId();

  String nextComplaintId();

  String nextNotificationId();

  DateTime now();
}

/// Demo repository that seeds clearly-labelled local examples. The seed data is
/// UI illustration, not real customer history.
class LocalDemoAccountRepository implements DemoAccountRepository {
  LocalDemoAccountRepository({this.clock});

  final DateTime? clock;
  int _addressCounter = 0;
  int _complaintCounter = 0;
  int _notificationCounter = 0;

  @override
  DateTime now() => clock ?? DateTime.now();

  @override
  List<SavedAddress> initialAddresses() => const [
    SavedAddress(
      id: 'addr-demo-001',
      label: 'Rumah',
      address: 'Jl. Kemang Timur No. 18, Jakarta Selatan (Demo)',
      isFavorite: true,
    ),
    SavedAddress(
      id: 'addr-demo-002',
      label: 'Kantor',
      address: 'Menara Sudirman Lt. 12, Jakarta Pusat (Demo)',
    ),
  ];

  @override
  List<CustomerNotification> initialNotifications() => [
    CustomerNotification(
      id: 'notif-demo-001',
      category: NotificationCategory.system,
      title: 'Mode DEMO aktif',
      message:
          'Aktivitas, alamat, pengaturan, pengaduan, dan notifikasi pada '
          'aplikasi ini disimpan di memori lokal. Tidak ada data yang dikirim '
          'ke server.',
      createdAt: now(),
    ),
  ];

  @override
  String nextAddressId() {
    _addressCounter += 1;
    return 'addr-demo-${now().millisecondsSinceEpoch}-$_addressCounter';
  }

  @override
  String nextComplaintId() {
    _complaintCounter += 1;
    return 'ADU-DEMO-${now().millisecondsSinceEpoch}-$_complaintCounter';
  }

  @override
  String nextNotificationId() {
    _notificationCounter += 1;
    return 'notif-demo-${now().millisecondsSinceEpoch}-$_notificationCounter';
  }
}
