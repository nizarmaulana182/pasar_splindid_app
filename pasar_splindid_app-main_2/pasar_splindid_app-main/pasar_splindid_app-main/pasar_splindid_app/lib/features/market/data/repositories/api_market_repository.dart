import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/data/public_data_api.dart';
import '../../domain/entities/market_sector.dart';
import '../../domain/repositories/market_repository.dart';

class ApiMarketRepository extends ChangeNotifier implements MarketRepository {
  ApiMarketRepository(this.publicData) {
    _subscription = publicData.watchCollection('stalls').listen(
      (records) {
        _sectors = records.map(_toMarketSector).toList(growable: false);
        notifyListeners();
      },
      onError: (Object error) {
        streamError = error.toString();
        notifyListeners();
      },
    );
  }

  final PublicDataApi publicData;
  late final StreamSubscription<List<PublicDataRecord>> _subscription;
  List<MarketSector> _sectors = const [];
  String? streamError;

  @override
  List<MarketSector> getSectors() => List.unmodifiable(_sectors);

  MarketSector _toMarketSector(PublicDataRecord record) {
    final data = record.data;
    final number = data['number'] ?? data['stallNumber'];
    final adminCategory = data['category']?.toString().toLowerCase();
    final category = switch (adminCategory) {
      'birds' => 'Burung',
      'fish' => 'Ikan Hias',
      'pets' => 'Hewan',
      'supplies' => 'Perlengkapan',
      _ => data['category']?.toString() ?? 'Lainnya',
    };
    final stallNumber = number is int ? number : int.tryParse('$number');
    return MarketSector(
      id: record.id,
      stallNumber: stallNumber,
      category: category,
      title: _text(data['name'] ?? data['title'], 'Stan pasar'),
      count: _text(data['count'] ?? data['productCount'], 'Tersedia'),
      zone: _text(data['zone'], stallNumber == null ? '' : 'Stan $stallNumber'),
      image: _text(data['photoUrl'] ?? data['imageUrl'], ''),
      detail: _text(data['detail'] ?? data['description'], ''),
      products: const ['Lihat katalog', 'Hubungi penjual'],
    );
  }

  String _text(Object? value, String fallback) {
    if (value == null) return fallback;
    final text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
