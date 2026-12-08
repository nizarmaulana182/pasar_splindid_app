import 'package:flutter/foundation.dart';

import '../../domain/entities/market_sector.dart';
import '../../domain/usecases/search_market_sectors.dart';

class SearchViewModel extends ChangeNotifier {
  SearchViewModel(this.searchMarketSectors);

  final SearchMarketSectors searchMarketSectors;
  String query = '';

  List<MarketSector> get results => searchMarketSectors.execute(query);

  void search(String value) {
    query = value;
    notifyListeners();
  }
}
