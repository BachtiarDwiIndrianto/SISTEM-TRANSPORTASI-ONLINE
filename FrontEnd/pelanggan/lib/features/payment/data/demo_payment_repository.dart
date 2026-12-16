abstract class DemoPaymentRepository {
  Duration get digitalTimeout;
  DateTime now();
  String nextAttemptId(String orderId);
}

class LocalDemoPaymentRepository implements DemoPaymentRepository {
  LocalDemoPaymentRepository({this.timeout = const Duration(minutes: 5)});

  final Duration timeout;
  int _counter = 0;

  @override
  Duration get digitalTimeout => timeout;

  @override
  DateTime now() => DateTime.now();

  @override
  String nextAttemptId(String orderId) {
    _counter++;
    return 'PAY-DEMO-${now().millisecondsSinceEpoch}-$_counter';
  }
}
