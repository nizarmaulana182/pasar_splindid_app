import '../entities/market_sector.dart';
import '../repositories/market_repository.dart';

class GetMarketSectors {
  const GetMarketSectors(this.repository);
  final MarketRepository repository;

  List<MarketSector> execute() => repository.getSectors();
}
