import 'package:flutter/foundation.dart';

import '../entities/market_sector.dart';

abstract interface class MarketRepository implements Listenable {
  List<MarketSector> getSectors();
}
