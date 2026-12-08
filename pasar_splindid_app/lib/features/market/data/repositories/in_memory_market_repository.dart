import '../../domain/entities/market_sector.dart';
import '../../domain/repositories/market_repository.dart';

class InMemoryMarketRepository implements MarketRepository {
  static const _sectors = [
    MarketSector(
      category: 'Burung',
      title: 'Pasar Burung',
      count: '32 stan',
      zone: 'Zona A',
      image: 'assets/images/market_bird.png',
      detail: 'Koleksi burung berkicau, sangkar unik, pakan & perlengkapan hobi terlengkap.',
      products: ['Kenari · Rp150.000', 'Sangkar · Rp85.000'],
    ),
    MarketSector(
      category: 'Ikan Hias',
      title: 'Pasar Ikan Hias',
      count: '28 stan',
      zone: 'Zona B',
      image: 'assets/images/koi.png',
      detail: 'Aneka ikan hias air tawar, akuarium kustom, tanaman aquascape & filter.',
      products: ['Guppy · Rp15.000', 'Cupang · Rp35.000'],
    ),
    MarketSector(
      category: 'Bunga',
      title: 'Pasar Bunga & Tanaman',
      count: '24 stan',
      zone: 'Zona C',
      image: 'assets/images/flowers.png',
      detail: 'Anggrek, tanaman hias, pot estetik, pupuk, dan media tanam untuk dekorasi rumah.',
      products: ['Anggrek · Rp65.000', 'Monstera · Rp45.000'],
    ),
    MarketSector(
      category: 'Hewan',
      title: 'Pasar Hewan Peliharaan',
      count: '18 stan',
      zone: 'Zona D',
      image: 'assets/images/hamster.png',
      detail: 'Kelinci, kucing, hamster & marmut sehat dengan pakan serta kandang ramah hewan.',
      products: ['Hamster · Rp50.000', 'Kelinci · Rp120.000'],
    ),
    MarketSector(
      category: 'Perlengkapan',
      title: 'Toko Perlengkapan Pasar',
      count: '20 stan',
      zone: 'Zona A–D',
      image: 'assets/images/aquascape.png',
      detail: 'Temukan pakan, kandang, sangkar, akuarium, dan perlengkapan perawatan.',
      products: ['Akuarium · Rp75.000', 'Kandang · Rp95.000'],
    ),
  ];

  @override
  List<MarketSector> getSectors() => List.unmodifiable(_sectors);
}
