import 'package:flutter/foundation.dart';

import '../../domain/entities/market_sector.dart';
import '../../domain/usecases/get_market_sectors.dart';

class MarketViewModel extends ChangeNotifier {
  MarketViewModel(this.getMarketSectors);

  final GetMarketSectors getMarketSectors;
  String selectedCategory = 'Semua';

  List<MarketSector> get allSectors => getMarketSectors.execute();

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
