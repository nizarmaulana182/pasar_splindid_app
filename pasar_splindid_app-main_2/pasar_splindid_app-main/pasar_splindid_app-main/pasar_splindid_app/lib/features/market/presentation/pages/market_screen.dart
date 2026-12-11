import 'package:flutter/material.dart';
import 'package:pasar_splindid_app/core/widgets/shared_widgets.dart';
import 'package:pasar_splindid_app/features/market/presentation/pages/route_guide_screen.dart';
import 'package:pasar_splindid_app/app/app_scope.dart';
import 'package:pasar_splindid_app/features/market/presentation/viewmodels/market_viewmodel.dart';
import 'package:pasar_splindid_app/features/market/domain/entities/market_sector.dart';
import 'package:pasar_splindid_app/core/data/public_data_api.dart';

List<String> _marketNavCategories(
  MarketViewModel viewModel,
  bool promoEnabled,
) => [
  'Semua',
  if (promoEnabled) 'Promo',
  ...{
    'Bunga',
    'Burung',
    'Ikan Hias',
    'Hewan',
    'Perlengkapan',
    ...viewModel.categories.where((category) => category != 'Semua'),
  },
];

String _effectiveCategory(MarketViewModel viewModel, bool promoEnabled) =>
    !promoEnabled && viewModel.selectedCategory == 'Promo'
    ? 'Semua'
    : viewModel.selectedCategory;

List<MarketSector> _sectorsForCategory(
  MarketViewModel viewModel,
  String category,
) => category == 'Promo'
    ? const []
    : category == 'Semua'
    ? viewModel.allSectors
    : viewModel.allSectors
          .where((sector) => sector.category == category)
          .toList();

Widget _marketImage(String source, {required double height}) {
  if (source.startsWith('https://') || source.startsWith('http://')) {
    return Image.network(
      source,
      width: double.infinity,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        height: height,
        color: const Color(0xFFE8F3E9),
        alignment: Alignment.center,
        child: const Icon(Icons.image_not_supported_outlined, color: forest),
      ),
    );
  }
  return Image.asset(
    source,
    width: double.infinity,
    height: height,
    fit: BoxFit.cover,
  );
}

class MarketPage extends StatefulWidget {
  const MarketPage({super.key});
  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      AppScope.of(context).dependencies.marketViewModel,
      AppScope.of(context).dependencies.settingsViewModel,
    ]),
    builder: (context, _) {
      final dependencies = AppScope.of(context).dependencies;
      final MarketViewModel viewModel = dependencies.marketViewModel;
      final promoEnabled =
          dependencies.settingsViewModel.notificationPreferences[1];
      final selected = _effectiveCategory(viewModel, promoEnabled);
      final visible = _sectorsForCategory(viewModel, selected);
      return PageBody(
        children: [
          const PageIntro(
            title: 'Jelajahi Pasar Splendid',
            description: 'Temukan flora, fauna, dan perlengkapan favorit dari pedagang lokal Malang.',
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _marketNavCategories(viewModel, promoEnabled)
                  .map(
                    (cat) => Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: ChoiceChip(
                        label: Text(
                          cat,
                          style: TextStyle(
                            fontSize: 9,
                            color: selected == cat
                                ? Colors.white
                                : const Color(0xFF435148),
                          ),
                        ),
                        selected: selected == cat,
                        onSelected: (_) => viewModel.selectCategory(cat),
                        selectedColor: forest,
                        backgroundColor: Colors.white,
                        showCheckmark: false,
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  selected == 'Promo'
                      ? 'Promo & penawaran'
                      : '${visible.length} stan terdaftar',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Buka hari ini • 07.00–17.00',
                      style: TextStyle(fontSize: 10, color: forest),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (selected == 'Promo')
            const AdminPromoList()
          else if (visible.isEmpty)
            const NoticeRow(
              icon: Icons.storefront_outlined,
              title: 'Belum ada stan',
              detail: 'Stan yang ditambahkan melalui panel admin web akan muncul di sini.',
            ),
          if (visible.isEmpty &&
              const {'Bunga', 'Burung', 'Ikan Hias', 'Hewan', 'Perlengkapan'}
                  .contains(selected))
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => openPage(
                  context,
                  SectorProductCatalogPage(category: selected),
                ),
                icon: const Icon(Icons.inventory_2_outlined),
                label: Text('Lihat produk $selected dari admin'),
              ),
            ),
          ...visible.map(
            (sector) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: MarketCard(
                category: sector.category,
                title: sector.title,
                count: sector.count,
                zone: sector.zone,
                image: sector.image,
                detail: sector.detail,
                product1: sector.products[0],
                product2: sector.products[1],
              ),
            ),
          ),
          const Text(
            'Harga dapat berubah. Konfirmasi ketersediaan langsung dengan pemilik stan sebelum berkunjung.',
            style: TextStyle(color: muted, fontSize: 9, height: 1.4),
          ),
        ],
      );
    },
  );
}

class MarketCatalogPage extends StatelessWidget {
  const MarketCatalogPage({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      AppScope.of(context).dependencies.marketViewModel,
      AppScope.of(context).dependencies.settingsViewModel,
    ]),
    builder: (context, _) {
      final dependencies = AppScope.of(context).dependencies;
      final viewModel = dependencies.marketViewModel;
      final promoEnabled =
          dependencies.settingsViewModel.notificationPreferences[1];
      final selected = _effectiveCategory(viewModel, promoEnabled);
      final visible = _sectorsForCategory(viewModel, selected);
      return PageBody(
        children: [
          const PageIntro(
            title: 'Katalog Toko Pasar',
            description:
                'Jelajahi toko dan produk unggulan pedagang Pasar Splendid.',
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _marketNavCategories(viewModel, promoEnabled)
                  .map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: ChoiceChip(
                        label: Text(
                          category,
                          style: TextStyle(
                            fontSize: 9,
                            color: selected == category
                                ? Colors.white
                                : const Color(0xFF435148),
                          ),
                        ),
                        selected: selected == category,
                        onSelected: (_) => viewModel.selectCategory(category),
                        selectedColor: forest,
                        backgroundColor: Colors.white,
                        showCheckmark: false,
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            selected == 'Promo'
                ? 'Promo & penawaran'
                : '${visible.length} stan terdaftar',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          if (selected == 'Promo')
            const AdminPromoList()
          else if (visible.isEmpty)
            const NoticeRow(
              icon: Icons.storefront_outlined,
              title: 'Belum ada stan',
              detail: 'Stan yang ditambahkan melalui panel admin web akan muncul di sini.',
            ),
          if (visible.isEmpty &&
              const {'Bunga', 'Burung', 'Ikan Hias', 'Hewan', 'Perlengkapan'}
                  .contains(selected))
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => openPage(
                  context,
                  SectorProductCatalogPage(category: selected),
                ),
                icon: const Icon(Icons.inventory_2_outlined),
                label: Text('Lihat produk $selected dari admin'),
              ),
            ),
          ...visible.map(
            (sector) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: StoreCatalogCard(sector: sector),
            ),
          ),
        ],
      );
    },
  );
}

class AdminPromoList extends StatelessWidget {
  const AdminPromoList({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: AppScope.of(context).dependencies.publicData
        .watchCollection('promos'),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const NoticeRow(
          icon: Icons.cloud_off_outlined,
          title: 'Promo belum dapat dimuat',
          detail: 'Pastikan backend admin dan database sedang berjalan.',
        );
      }
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final promos = (snapshot.data ?? const []).where((record) {
        final data = record.data;
        final startDate = data['startDate']?.toString() ?? '';
        final endDate = data['endDate']?.toString() ?? '';
        return isPubliclyActive(data) &&
            (startDate.isEmpty || startDate.compareTo(today) <= 0) &&
            (endDate.isEmpty || endDate.compareTo(today) >= 0);
      }).toList();
      if (snapshot.connectionState == ConnectionState.waiting &&
          promos.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(12),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (promos.isEmpty) {
        return const NoticeRow(
          icon: Icons.local_offer_outlined,
          title: 'Belum ada promo aktif',
          detail: 'Promo aktif dari panel admin akan muncul di sini.',
        );
      }
      return Column(
        children: [
          for (final promo in promos)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.local_offer_outlined,
                        color: forest,
                        size: 18,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          _promoText(
                            promo.data['name'],
                            'Promo Pasar Splendid',
                          ),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '${_promoText(promo.data['discountPercent'], '0')}% OFF',
                        style: const TextStyle(
                          color: forest,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _promoText(promo.data['description'], ''),
                    style: const TextStyle(
                      color: muted,
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_promoText(promo.data['startDate'], 'Mulai sekarang')} – ${_promoText(promo.data['endDate'], 'tanpa tanggal akhir')}',
                    style: const TextStyle(
                      color: forest,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );

  static String _promoText(Object? value, String fallback) =>
      value == null || value.toString().trim().isEmpty
      ? fallback
      : value.toString().trim();
}

class StoreCatalogCard extends StatelessWidget {
  const StoreCatalogCard({super.key, required this.sector});

  final MarketSector sector;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
          child: _marketImage(sector.image, height: 142),
        ),
        Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F3E9),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      sector.category.toUpperCase(),
                      style: const TextStyle(
                        color: forest,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${sector.count} • ${sector.zone}',
                    style: const TextStyle(color: muted, fontSize: 9),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Text(
                sector.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                sector.detail,
                style: const TextStyle(
                  color: muted,
                  height: 1.35,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Produk unggulan',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 5),
              Wrap(
                spacing: 5,
                runSpacing: 5,
                children: sector.products
                    .map((product) => PriceTag(product))
                    .toList(),
              ),
              const SizedBox(height: 11),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => openPage(
                    context,
                    StallDirectoryPage(category: sector.category),
                  ),
                  icon: const Icon(Icons.storefront_outlined, size: 17),
                  label: const Text('Lihat katalog toko'),
                  style: FilledButton.styleFrom(backgroundColor: forest),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class MarketCard extends StatelessWidget {
  const MarketCard({
    super.key,
    required this.category,
    required this.title,
    required this.count,
    required this.zone,
    required this.image,
    required this.detail,
    required this.product1,
    required this.product2,
  });
  final String category, title, count, zone, image, detail, product1, product2;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => openPage(context, SectorPage(category: category)),
    borderRadius: BorderRadius.circular(14),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _marketImage(image, height: 143),
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 12, 13, 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEAEC),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          category.toUpperCase(),
                          style: const TextStyle(
                            color: Color(0xFFBD2932),
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '$count • $zone',
                        style: const TextStyle(color: muted, fontSize: 10),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    detail,
                    style: const TextStyle(
                      color: muted,
                      height: 1.35,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Produk unggulan • mulai dari',
                    style: TextStyle(fontSize: 10, color: Color(0xFF46544A)),
                  ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 5,
                    children: [PriceTag(product1), PriceTag(product2)],
                  ),
                  const SizedBox(height: 9),
                  SizedBox(
                    width: double.infinity,
                    height: 37,
                    child: FilledButton.icon(
                      onPressed: () => openPage(
                        context,
                        StallDirectoryPage(category: category),
                      ),
                      icon: const Icon(Icons.arrow_forward, size: 16),
                      label: const Text(
                        'Lihat Semua Stan',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: FilledButton.styleFrom(backgroundColor: forest),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class PriceTag extends StatelessWidget {
  const PriceTag(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFFFEEF0),
      borderRadius: BorderRadius.circular(5),
    ),
    child: Text(
      text,
      style: const TextStyle(color: Color(0xFFB12831), fontSize: 9),
    ),
  );
}

class SectorPage extends StatelessWidget {
  const SectorPage({super.key, required this.category});
  final String category;
  @override
  Widget build(BuildContext context) {
    final sectors = AppScope.of(context).dependencies.marketViewModel.allSectors
        .where((sector) => sector.category == category)
        .toList();
    return SubPage(
      title: 'Pasar $category',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Stan di kategori $category',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          if (sectors.isEmpty)
            const Text(
              'Belum ada stan untuk kategori ini.',
              style: TextStyle(color: muted),
            ),
          ...sectors.map(
            (sector) => StallResult(
              stall: '${sector.title} • ${sector.zone}',
              onTap: () => openPage(
                context,
                SectorProductCatalogPage(
                  category: category,
                  stallId: sector.id,
                  stallNumber: sector.stallNumber,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () =>
                openPage(context, StallDirectoryPage(category: category)),
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Lihat semua stan'),
            style: FilledButton.styleFrom(backgroundColor: forest),
          ),
        ],
      ),
    );
  }
}

(String, String, String) sectorData(String category) {
  switch (category) {
    case 'Burung':
      return (
        'assets/images/market_bird.png',
        'Ragam burung berkicau, sangkar unik, pakan, dan perlengkapan hobi dari pedagang lokal.',
        'Zona A',
      );
    case 'Ikan Hias':
      return (
        'assets/images/koi.png',
        'Ikan warna-warni, perlengkapan akuarium, dan tanaman untuk aquascape.',
        'Zona B',
      );
    case 'Bunga':
      return (
        'assets/images/flowers.png',
        'Bunga segar dan tanaman hias untuk mempercantik rumah dan taman.',
        'Zona C',
      );
    case 'Perlengkapan':
      return (
        'assets/images/aquascape.png',
        'Pakan, kandang, sangkar, akuarium, dan perlengkapan perawatan.',
        'Zona A–D',
      );
    default:
      return (
        'assets/images/hamster.png',
        'Temukan hewan peliharaan dan kebutuhan perawatan hariannya.',
        'Zona D',
      );
  }
}

class StallDirectoryPage extends StatelessWidget {
  const StallDirectoryPage({super.key, required this.category});
  final String category;
  @override
  Widget build(BuildContext context) {
    final sectors = AppScope.of(context).dependencies.marketViewModel.allSectors
        .where((sector) => sector.category == category)
        .toList();
    return SubPage(
      title: 'Katalog Stan $category',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Pilih toko di sektor $category',
            style: const TextStyle(color: muted),
          ),
          const SizedBox(height: 10),
          if (sectors.isEmpty)
            const Text(
              'Belum ada stan untuk kategori ini.',
              style: TextStyle(color: muted),
            ),
          ...sectors.map((sector) {
            final stall = '${sector.title} • ${sector.zone}';
            return StallResult(
              stall: stall,
              onTap: () => openPage(
                context,
                SectorProductCatalogPage(
                  category: category,
                  stallId: sector.id,
                  stallNumber: sector.stallNumber,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _CatalogProductData {
  const _CatalogProductData({
    required this.image,
    required this.name,
    required this.price,
    required this.summary,
    required this.detail,
    required this.guide,
  });

  final String image;
  final String name;
  final String price;
  final String summary;
  final String detail;
  final String guide;
}

class _StoreCatalogData {
  const _StoreCatalogData({
    required this.storeName,
    required this.stall,
    required this.startingPrice,
    required this.products,
  });

  final String storeName;
  final String stall;
  final String startingPrice;
  final List<_CatalogProductData> products;
}

const _storeCatalogs = <String, _StoreCatalogData>{
  'Burung': _StoreCatalogData(
    storeName: 'Kenari Jaya',
    stall: 'Stan A-03',
    startingPrice: 'Mulai Rp20.000',
    products: [
      _CatalogProductData(
        image: 'assets/images/birds.png',
        name: 'Kenari',
        price: 'Rp150.000',
        summary: 'Burung kenari pilihan.',
        detail: 'Pilihan warna dan suara beragam.',
        guide: 'Tanyakan kondisi dan perawatan kepada pedagang.',
      ),
      _CatalogProductData(
        image: 'assets/images/market_bird.png',
        name: 'Sangkar Burung',
        price: 'Rp85.000',
        summary: 'Sangkar untuk burung kecil.',
        detail: 'Ukuran dan model dapat dipilih.',
        guide: 'Sesuaikan ukuran sangkar dengan jenis burung.',
      ),
      _CatalogProductData(
        image: 'assets/images/birds.png',
        name: 'Pakan Burung',
        price: 'Rp20.000',
        summary: 'Pakan harian burung.',
        detail: 'Tersedia beberapa pilihan campuran.',
        guide: 'Ikuti saran takaran dari penjual.',
      ),
    ],
  ),
  'Ikan Hias': _StoreCatalogData(
    storeName: 'Budi Aquarium',
    stall: 'Stan B-12',
    startingPrice: 'Mulai Rp15.000',
    products: [
      _CatalogProductData(
        image: 'assets/images/guppy.png',
        name: 'Ikan Guppy',
        price: 'Rp15.000',
        summary: 'Ikan hias kecil dengan warna menarik.',
        detail: 'Pilihan warna mengikuti stok.',
        guide: 'Gunakan air yang sesuai dan aklimatisasi sebelum dipindahkan.',
      ),
      _CatalogProductData(
        image: 'assets/images/koi.png',
        name: 'Ikan Koi',
        price: 'Rp35.000',
        summary: 'Ikan koi untuk kolam hias.',
        detail: 'Ukuran dan corak bervariasi.',
        guide: 'Tanyakan kebutuhan kolam dan pakan kepada penjual.',
      ),
      _CatalogProductData(
        image: 'assets/images/aquascape.png',
        name: 'Tanaman Aquascape',
        price: 'Rp10.000',
        summary: 'Tanaman untuk dekorasi akuarium.',
        detail: 'Jenis tanaman mengikuti ketersediaan.',
        guide: 'Pastikan pencahayaan sesuai dengan jenis tanaman.',
      ),
    ],
  ),
  'Hewan': _StoreCatalogData(
    storeName: 'Sahabat Satwa',
    stall: 'Stan D-04',
    startingPrice: 'Mulai Rp50.000',
    products: [
      _CatalogProductData(
        image: 'assets/images/hamster.png',
        name: 'Hamster',
        price: 'Rp50.000',
        summary: 'Hamster peliharaan.',
        detail: 'Tanyakan usia dan kondisi hewan kepada penjual.',
        guide: 'Siapkan kandang, air, dan pakan sebelum dibawa pulang.',
      ),
      _CatalogProductData(
        image: 'assets/images/rabbit.png',
        name: 'Kelinci',
        price: 'Rp120.000',
        summary: 'Kelinci untuk dipelihara.',
        detail: 'Pilihan jenis dan warna mengikuti stok.',
        guide: 'Sediakan ruang aman dan pakan yang sesuai.',
      ),
      _CatalogProductData(
        image: 'assets/images/hamster.png',
        name: 'Pakan Hewan Kecil',
        price: 'Rp18.000',
        summary: 'Pakan untuk hewan kecil.',
        detail: 'Ukuran kemasan mengikuti stok.',
        guide: 'Pilih pakan sesuai jenis dan usia hewan.',
      ),
    ],
  ),
  'Perlengkapan': _StoreCatalogData(
    storeName: 'Perlengkapan Splendid',
    stall: 'Zona A–D',
    startingPrice: 'Mulai Rp10.000',
    products: [
      _CatalogProductData(
        image: 'assets/images/aquascape.png',
        name: 'Akuarium',
        price: 'Rp75.000',
        summary: 'Akuarium untuk ikan hias.',
        detail: 'Ukuran dan bentuk mengikuti stok.',
        guide: 'Pilih ukuran sesuai jumlah ikan dan ruang yang tersedia.',
      ),
      _CatalogProductData(
        image: 'assets/images/market_bird.png',
        name: 'Kandang & Sangkar',
        price: 'Rp95.000',
        summary: 'Kandang untuk hewan peliharaan.',
        detail: 'Beberapa ukuran tersedia.',
        guide: 'Pastikan kandang cukup luas dan memiliki sirkulasi udara.',
      ),
      _CatalogProductData(
        image: 'assets/images/koi.png',
        name: 'Pakan & Perawatan',
        price: 'Rp10.000',
        summary: 'Perlengkapan perawatan hewan dan ikan.',
        detail: 'Merek dan jenis mengikuti stok.',
        guide: 'Tanyakan kecocokan produk kepada pedagang.',
      ),
    ],
  ),
};

class SectorProductCatalogPage extends StatelessWidget {
  const SectorProductCatalogPage({
    super.key,
    required this.category,
    this.stallId,
    this.stallNumber,
  });

  final String category;
  final String? stallId;
  final int? stallNumber;

  static const _collectionByCategory = <String, String>{
    'Bunga': 'flowers',
    'Burung': 'birds',
    'Ikan Hias': 'fish',
    'Hewan': 'pets',
    'Perlengkapan': 'supplies',
  };

  @override
  Widget build(BuildContext context) {
    final collection = _collectionByCategory[category];
    if (collection == null) {
      return SubPage(
        title: 'Katalog $category',
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: NoticeRow(
            icon: Icons.storefront_outlined,
            title: 'Kategori belum tersedia',
            detail:
                'Kategori ini belum memiliki koleksi produk di panel admin.',
          ),
        ),
      );
    }
    final publicData = AppScope.of(context).dependencies.publicData;
    return SubPage(
      title: 'Katalog $category',
      child: StreamBuilder(
        stream: publicData.watchCollection(collection),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: NoticeRow(
                icon: Icons.cloud_off_outlined,
                title: 'Katalog belum dapat dimuat',
                detail: 'Pastikan backend admin dan database sedang berjalan.',
              ),
            );
          }
          var products = (snapshot.data ?? const [])
              .where((record) => isPubliclyActive(record.data))
              .toList();
          if (stallId != null) {
            products = products.where((record) {
              final linkedStall = record.data['stallId']?.toString();
              return linkedStall == stallId ||
                  (linkedStall == null && stallNumber == 1);
            }).toList();
          }
          if (snapshot.connectionState == ConnectionState.waiting &&
              products.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                category.toUpperCase(),
                style: const TextStyle(
                  color: forest,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Produk dari panel admin',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                '${products.length} produk aktif',
                style: const TextStyle(color: muted, fontSize: 10),
              ),
              const SizedBox(height: 12),
              if (products.isEmpty)
                const NoticeRow(
                  icon: Icons.inventory_2_outlined,
                  title: 'Belum ada produk aktif',
                  detail: 'Produk yang diaktifkan di admin akan muncul otomatis di sini.',
                ),
              for (final product in products)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ApiProductCard(record: product),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ApiProductCard extends StatelessWidget {
  const _ApiProductCard({required this.record});

  final PublicDataRecord record;

  @override
  Widget build(BuildContext context) {
    final data = record.data;
    final imageUrl = data['imageUrl'] is String
        ? data['imageUrl'] as String
        : '';
    final price = _formatMarketPrice(data['price']);
    final stock = data['stock']?.toString();
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: imageUrl.startsWith('http')
                ? Image.network(
                    imageUrl,
                    width: 76,
                    height: 76,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _productImageFallback(),
                  )
                : _productImageFallback(),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['name']?.toString() ?? 'Produk',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                if (data['species'] is String &&
                    (data['species'] as String).isNotEmpty)
                  Text(
                    data['species'] as String,
                    style: const TextStyle(color: muted, fontSize: 10),
                  ),
                const SizedBox(height: 4),
                Text(
                  price,
                  style: const TextStyle(
                    color: forest,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
                if (stock != null && stock.isNotEmpty)
                  Text(
                    'Stok: $stock${data['unit'] is String ? ' ${data['unit']}' : ''}',
                    style: const TextStyle(color: muted, fontSize: 9),
                  ),
                if (data['description'] is String &&
                    (data['description'] as String).isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    data['description'] as String,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 10,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _productImageFallback() => Container(
    width: 76,
    height: 76,
    color: const Color(0xFFE8F3E9),
    alignment: Alignment.center,
    child: const Icon(Icons.image_outlined, color: forest),
  );
}

String _formatMarketPrice(Object? value) {
  final amount = value is num ? value : num.tryParse(value?.toString() ?? '');
  if (amount == null) return 'Harga hubungi penjual';
  final digits = amount.round().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );
  return 'Rp$digits';
}

class MawarCatalogPage extends StatelessWidget {
  const MawarCatalogPage({super.key});

  @override
  Widget build(BuildContext context) => SubPage(
    title: 'Mawar Segar Malang',
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F3E9),
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Text(
                'BUNGA',
                style: TextStyle(
                  color: forest,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Spacer(),
            const Text(
              'Stan C-03',
              style: TextStyle(color: muted, fontSize: 10),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Mawar Segar Malang',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 5),
        const Row(
          children: [
            Expanded(
              child: Text(
                'Jam 07.00–17.00',
                style: TextStyle(color: muted, fontSize: 10),
              ),
            ),
            Text(
              'Mulai Rp15.000',
              style: TextStyle(
                color: forest,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Row(
          children: [
            Expanded(
              child: Text(
                'Katalog stan',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ),
            Text('3 produk', style: TextStyle(color: muted, fontSize: 10)),
          ],
        ),
        const SizedBox(height: 10),
        const _CatalogProductCard(
          image: 'assets/images/flowers.png',
          name: 'Mawar Merah Potong',
          price: 'Rp15.000',
          summary: 'Bunga potong segar untuk hias meja.',
          detail: '1 batang; siap dipajang; warna merah pekat.',
          guide: 'Potong pangkal batang; simpan di vas berisi air.',
        ),
        const SizedBox(height: 10),
        const _CatalogProductCard(
          image: 'assets/images/flowers.png',
          name: 'Mawar Putih Potong',
          price: 'Rp18.000',
          summary: 'Bunga potong elegan untuk dekorasi.',
          detail: '1 batang; siap dipajang; warna putih bersih.',
          guide: 'Potong pangkal batang; simpan di vas berisi air.',
        ),
        const SizedBox(height: 10),
        const _CatalogProductCard(
          image: 'assets/images/flowers.png',
          name: 'Buket Mawar Merah',
          price: 'Rp45.000',
          summary: 'Jambak mawar untuk kado atau dekorasi.',
          detail: '5 batang; siap dipajang; warna merah pekat.',
          guide: 'Potong pangkal batang; simpan di vas berisi air.',
        ),
        const SizedBox(height: 10),
        const Text(
          'Contoh katalog • Harga & ketersediaan perlu dikonfirmasi langsung dengan pemilik stan sebelum berkunjung.',
          style: TextStyle(color: muted, fontSize: 10, height: 1.45),
        ),
      ],
    ),
  );
}

class _CatalogProductCard extends StatelessWidget {
  const _CatalogProductCard({
    required this.image,
    required this.name,
    required this.price,
    required this.summary,
    required this.detail,
    required this.guide,
  });

  final String image;
  final String name;
  final String price;
  final String summary;
  final String detail;
  final String guide;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset(
                image,
                width: 76,
                height: 76,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    price,
                    style: const TextStyle(
                      color: forest,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    summary,
                    style: const TextStyle(color: muted, fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            style: const TextStyle(
              color: Color(0xFF4E5A52),
              fontSize: 10,
              height: 1.35,
            ),
            children: [
              const TextSpan(
                text: 'Detail: ',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: detail),
            ],
          ),
        ),
        Text.rich(
          TextSpan(
            style: const TextStyle(
              color: Color(0xFF4E5A52),
              fontSize: 10,
              height: 1.35,
            ),
            children: [
              const TextSpan(
                text: 'Panduan: ',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: guide),
            ],
          ),
        ),
      ],
    ),
  );
}

class StallResult extends StatelessWidget {
  const StallResult({super.key, required this.stall, required this.onTap});
  final String stall;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    elevation: 0,
    child: ListTile(
      onTap: onTap,
      leading: const CircleAvatar(
        backgroundColor: Color(0xFFEAF3EB),
        child: Icon(Icons.storefront, color: forest),
      ),
      title: Text(
        stall,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
      subtitle: const Text(
        'Buka hari ini • 07.00–17.00',
        style: TextStyle(fontSize: 10),
      ),
      trailing: const Icon(Icons.chevron_right),
    ),
  );
}

class StallDetailPage extends StatelessWidget {
  const StallDetailPage({super.key, required this.stall});
  final String stall;
  @override
  Widget build(BuildContext context) => SubPage(
    title: stall,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.storefront, color: forest, size: 48),
          const SizedBox(height: 12),
          Text(
            stall,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 7),
          const Text(
            'Pedagang lokal Pasar Splendid Malang. Kunjungi stan untuk melihat pilihan produk dan bertanya langsung.',
            style: TextStyle(color: muted, height: 1.4),
          ),
          const SizedBox(height: 16),
          const NoticeRow(
            icon: Icons.access_time,
            title: 'Buka hari ini',
            detail: '07.00–17.00',
          ),
          const NoticeRow(
            icon: Icons.location_on_outlined,
            title: 'Pasar Splendid',
            detail: 'Jalan Brawijaya, Kota Malang',
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => openPage(context, RouteGuidePage(stall: stall)),
              icon: const Icon(Icons.directions),
              label: const Text('Lihat rute di peta'),
              style: FilledButton.styleFrom(backgroundColor: forest),
            ),
          ),
        ],
      ),
    ),
  );
}
