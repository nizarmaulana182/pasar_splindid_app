import '../../domain/entities/market_map.dart';
import '../../domain/repositories/map_repository.dart';

class InMemoryMapRepository implements MapRepository {
  static const _map = MarketMap(
    defaultStall: 'B-12',
    filters: ['Semua sektor', 'Stan buka sekarang', 'Tampilkan jalur utama'],
  );

  @override
  MarketMap getMap() => _map;
}
