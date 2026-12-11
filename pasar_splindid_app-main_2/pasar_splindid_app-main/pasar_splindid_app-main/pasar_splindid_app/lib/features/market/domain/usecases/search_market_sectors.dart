import '../entities/market_sector.dart';
import '../repositories/market_repository.dart';

class SearchMarketSectors {
  const SearchMarketSectors(this.repository);
  final MarketRepository repository;

  List<MarketSector> execute(String query) {
    final cleanQuery = query.trim().toLowerCase();
    final sectors = repository.getSectors();
    if (cleanQuery.isEmpty) return sectors;
    return sectors
        .where(
          (sector) =>
              sector.category.toLowerCase().contains(cleanQuery) ||
              sector.title.toLowerCase().contains(cleanQuery) ||
              sector.detail.toLowerCase().contains(cleanQuery),
        )
        .toList();
  }
}
