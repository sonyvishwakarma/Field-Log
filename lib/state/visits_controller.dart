import 'package:flutter/foundation.dart';

import '../data/visit_repository.dart';
import '../models/shop_visit.dart';

class VisitsController extends ChangeNotifier {
  VisitsController(this.repository);
  final VisitRepository repository;
  List<ShopVisit> visits = [];
  bool busy = false;
  Future<void> load() async {
    visits = await repository.getVisits();
    notifyListeners();
  }

  Future<void> saveLocalFirst({
    required String shopName,
    required VisitOutcome outcome,
    String? note,
    String? photoPath,
  }) async {
    await repository.saveLocalFirst(
      shopName: shopName,
      outcome: outcome,
      note: note,
      photoPath: photoPath,
    );
    await load();
  }

  Future<void> retry(String id) async {
    busy = true;
    notifyListeners();
    await repository.retryVisit(id);
    await load();
    busy = false;
    notifyListeners();
  }

  Future<void> syncAll() async {
    busy = true;
    notifyListeners();
    await repository.syncPending();
    await load();
    busy = false;
    notifyListeners();
  }
}
