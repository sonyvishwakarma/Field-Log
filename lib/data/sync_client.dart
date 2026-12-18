import '../models/shop_visit.dart';
class FakeSyncClient {
  FakeSyncClient({this.latency = const Duration(milliseconds: 450)});
  final Duration latency;
  bool simulateFailure = false;
  final Set<String> acceptedIds = {};
  Future<void> send(String visitUuid, ShopVisit visit) async { await Future<void>.delayed(latency); if(simulateFailure) throw StateError('Simulated offline/failure'); acceptedIds.add(visitUuid); }
}
