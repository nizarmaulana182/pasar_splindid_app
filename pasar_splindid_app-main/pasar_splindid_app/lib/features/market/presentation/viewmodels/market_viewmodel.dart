import 'package:flutter/foundation.dart';

import '../../domain/entities/market_sector.dart';
import '../../domain/usecases/get_market_sectors.dart';
import '../../data/repositories/in_memory_market_repository.dart';

class MarketViewModel extends ChangeNotifier {
  MarketViewModel(this.getMarketSectors, this.repository) {
    repository.addListener(notifyListeners);
  }

  final GetMarketSectors getMarketSectors;
  final InMemoryMarketRepository repository;
  String selectedCategory = 'Semua';

  List<MarketSector> get allSectors => getMarketSectors.execute();
  List<String> get categories => [
    'Semua',
    ...{for (final sector in allSectors) sector.category},
  ];

  void addSector(MarketSector sector) => repository.addSector(sector);
  void removeSector(MarketSector sector) {
    repository.removeSector(sector);
    if (selectedCategory == sector.category &&
        !allSectors.any((item) => item.category == selectedCategory)) {
      selectedCategory = 'Semua';
    }
  }

  List<MarketSector> get visibleSectors =>
      selectedCategory == 'Semua'
      ? allSectors
      : allSectors
            .where((sector) => sector.category == selectedCategory)
            .toList();

  void selectCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }
}
