import 'package:flutter/foundation.dart';

import '../../domain/usecases/get_market_map.dart';

class MapViewModel extends ChangeNotifier {
  MapViewModel(this.getMarketMap)
    : selectedStall = getMarketMap.execute().defaultStall,
      mapFilter = getMarketMap.execute().filters.first;

  final GetMarketMap getMarketMap;
  String selectedStall;
  String mapFilter;
  String searchQuery = '';

  List<String> get filters => getMarketMap.execute().filters;

  void search(String value) {
    searchQuery = value;
    selectedStall = value.trim().isEmpty
        ? getMarketMap.execute().defaultStall
        : '';
    notifyListeners();
  }

  void selectStall(String stall) {
    selectedStall = stall;
    notifyListeners();
  }

  void selectFilter(String filter) {
    mapFilter = filter;
    notifyListeners();
  }
}
