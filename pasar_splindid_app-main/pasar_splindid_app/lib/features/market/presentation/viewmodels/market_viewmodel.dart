import 'package:flutter/foundation.dart';

import '../../domain/entities/market_sector.dart';
import '../../domain/usecases/get_market_sectors.dart';
import '../../domain/repositories/market_repository.dart';

class MarketViewModel extends ChangeNotifier {
  MarketViewModel(this.getMarketSectors, this.repository) {
    repository.addListener(notifyListeners);
  }

  final GetMarketSectors getMarketSectors;
  final MarketRepository repository;
  String selectedCategory = 'Semua';

  List<MarketSector> get allSectors => getMarketSectors.execute();
  List<String> get categories => [
    'Semua',
    ...{for (final sector in allSectors) sector.category},
  ];

  List<MarketSector> get visibleSectors => selectedCategory == 'Semua'
      ? allSectors
      : allSectors
            .where((sector) => sector.category == selectedCategory)
            .toList();

  void selectCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  @override
  void dispose() {
    repository.removeListener(notifyListeners);
    super.dispose();
  }
}
