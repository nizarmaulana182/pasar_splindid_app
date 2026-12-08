import '../entities/market_sector.dart';

abstract interface class MarketRepository {
  List<MarketSector> getSectors();
}
