import '../../domain/entities/market_sector.dart';
import '../../domain/repositories/market_repository.dart';
import 'package:flutter/foundation.dart';

class InMemoryMarketRepository extends ChangeNotifier implements MarketRepository {
  final List<MarketSector> _sectors = [];

  @override
  List<MarketSector> getSectors() => List.unmodifiable(_sectors);

  void addSector(MarketSector sector) {
    _sectors.add(sector);
    notifyListeners();
  }

  void removeSector(MarketSector sector) {
    _sectors.remove(sector);
    notifyListeners();
  }
}
