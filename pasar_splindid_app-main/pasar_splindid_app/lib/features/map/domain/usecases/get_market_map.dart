import '../entities/market_map.dart';
import '../repositories/map_repository.dart';

class GetMarketMap {
  const GetMarketMap(this.repository);
  final MapRepository repository;

  MarketMap execute() => repository.getMap();
}
