import 'package:flutter/material.dart';
import 'package:pasar_splindid_app/core/data/firestore_public_data.dart';
import 'package:pasar_splindid_app/app/app_scope.dart';
import 'package:pasar_splindid_app/core/widgets/shared_widgets.dart';
import 'package:pasar_splindid_app/features/map/presentation/viewmodels/map_viewmodel.dart';
import 'package:pasar_splindid_app/features/market/presentation/pages/market_screen.dart';
import 'package:pasar_splindid_app/features/market/presentation/pages/route_guide_screen.dart';
import 'package:pasar_splindid_app/features/market/domain/entities/market_sector.dart';
import 'package:url_launcher/url_launcher.dart';
<<<<<<< Updated upstream
import 'open_street_map_view.dart';
=======

import 'google_maps_embed.dart';
>>>>>>> Stashed changes

const _marketLatitude = -7.9772;
const _marketLongitude = 112.6312;

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final search = TextEditingController();
  Future<void> _openOpenStreetMap() async {
    final uri = Uri.https('www.openstreetmap.org', '/', {
      'mlat': '$_marketLatitude',
      'mlon': '$_marketLongitude',
      'zoom': '17',
    });
    await _openMapLink(uri);
  }

  Future<void> _openMarketDirections() async {
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': 'Pasar Splendid Malang, Jl. Brawijaya, Kota Malang',
      'travelmode': 'walking',
    });
    await _openMapLink(uri);
  }

  Future<void> _openMapLink(Uri uri) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      showInfo(
        context,
        'Peta tidak dapat dibuka',
        'Coba buka OpenStreetMap melalui browser.',
      );
    }
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      AppScope.of(context).dependencies.mapViewModel,
      AppScope.of(context).dependencies.marketViewModel,
    ]),
    builder: (context, _) {
      final MapViewModel viewModel = AppScope.of(context)
          .dependencies
          .mapViewModel;
      final sectors = AppScope.of(context)
          .dependencies
          .marketViewModel
          .allSectors;
      final selectedMatches = sectors
          .where((sector) => sector.title == viewModel.selectedStall)
          .toList();
      final selectedSector = selectedMatches.isEmpty
          ? null
          : selectedMatches.first;
      final stalls = sectors
          .map((sector) => (sector.title, sector.category))
          .toList();
      final selected = viewModel.selectedStall;
      final query = viewModel.searchQuery.trim().toLowerCase();
      final filteredStalls = stalls.where((stall) {
        return query.isEmpty ||
            stall.$1.toLowerCase().contains(query) ||
            stall.$2.toLowerCase().contains(query);
      }).toList();

      return PageBody(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          const PageIntro(
            title: 'Peta Pasar Splendid',
            description: 'Lihat lokasi Pasar Splendid dan cari stan di peta.',
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: SizedBox(
                    height: 300,
                    child: const OpenStreetMapView(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pasar Splendid Malang',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Jl. Brawijaya, Klojen, Kota Malang',
                        style: TextStyle(color: muted, fontSize: 10),
                      ),
                      const SizedBox(height: 11),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _openOpenStreetMap,
                              icon: const Icon(Icons.map_outlined, size: 17),
                              label: const Text('Buka OpenStreetMap'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: forest,
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _openMarketDirections,
                              icon: const Icon(Icons.directions, size: 17),
                              label: const Text('Petunjuk Arah'),
                              style: FilledButton.styleFrom(
                                backgroundColor: forest,
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 5, left: 4),
            child: Text(
              'Peta OpenStreetMap • Pasar Splendid, Malang',
              style: TextStyle(fontSize: 9, color: muted),
            ),
          ),
          const SizedBox(height: 8),
          const FirebaseMarketLocations(),
          const SizedBox(height: 8),
          ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 12),
            backgroundColor: Colors.white,
            collapsedBackgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            collapsedShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            leading: const Icon(Icons.grid_view_rounded, color: forest),
            title: const Text(
              'Denah stan pasar',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            subtitle: const Text(
              'Cari dan pilih stan di dalam pasar',
              style: TextStyle(fontSize: 10),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                child: Column(
                  children: [
                    TextField(
                      controller: search,
                      onChanged: viewModel.search,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search, size: 19),
                        hintText: 'Cari stan atau sektor...',
                        isDense: true,
                        filled: true,
                        fillColor: const Color(0xFFF6F7F4),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: IconButton(
                          tooltip: 'Filter',
                          onPressed: () async {
                            final value = await showMapFilters(
                              context,
                              filters: viewModel.filters,
                            );
                            if (value != null) viewModel.selectFilter(value);
                          },
                          icon: const Icon(Icons.tune, color: forest, size: 19),
                        ),
                      ),
                    ),
                    if (viewModel.mapFilter != 'Semua sektor')
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Chip(
                            label: Text(
                              viewModel.mapFilter,
                              style: const TextStyle(
                                fontSize: 9,
                                color: forest,
                              ),
                            ),
                            backgroundColor: const Color(0xFFE8F3E9),
                            side: BorderSide.none,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        for (final stall in filteredStalls)
                          ChoiceChip(
                            label: Text('${stall.$1} • ${stall.$2}'),
                            selected: selected == stall.$1,
                            onSelected: (_) => viewModel.selectStall(stall.$1),
                            selectedColor: const Color(0xFFE1EFE3),
                            labelStyle: TextStyle(
                              fontSize: 10,
                              color: selected == stall.$1
                                  ? forest
                                  : const Color(0xFF4D5A51),
                              fontWeight: selected == stall.$1
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                    if (filteredStalls.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          'Stan tidak ditemukan.',
                          style: TextStyle(color: muted, fontSize: 11),
                        ),
                      ),
                    if (selectedSector != null) ...[
                      const SizedBox(height: 8),
                      MapSelectedCard(
                        sector: selectedSector,
                        onOpen: () => openPage(
                          context,
                          SectorProductCatalogPage(
                            category: selectedSector.category,
                            stallId: selectedSector.id,
                            stallNumber: selectedSector.stallNumber,
                          ),
                        ),
                        onRoute: () =>
                            openPage(context, RouteGuidePage(stall: selected)),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}
<<<<<<< Updated upstream
=======

class FirebaseMarketLocations extends StatelessWidget {
  const FirebaseMarketLocations({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: AppScope.of(context).dependencies.publicData
        .watchCollection('market_locations'),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const NoticeRow(
          icon: Icons.cloud_off_outlined,
          title: 'Lokasi admin belum dapat dimuat',
          detail: 'Periksa koneksi Firestore dan aturan baca publik.',
        );
      }
      final locations = (snapshot.data ?? const [])
          .where((record) => isPubliclyActive(record.data))
          .toList();
      if (snapshot.connectionState == ConnectionState.waiting &&
          locations.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(12),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (locations.isEmpty) {
        return const NoticeRow(
          icon: Icons.location_on_outlined,
          title: 'Belum ada lokasi tambahan',
          detail:
              'Lokasi yang dimasukkan dari panel admin akan muncul di sini.',
        );
      }
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Lokasi dari admin',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
            const SizedBox(height: 6),
            for (final record in locations)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.location_on_outlined, color: forest),
                title: Text(_value(record.data['name'], 'Lokasi pasar')),
                subtitle: Text(
                  [
                    if (_value(record.data['sector'], '').isNotEmpty)
                      _value(record.data['sector'], ''),
                    if (_value(record.data['category'], '').isNotEmpty)
                      _value(record.data['category'], ''),
                    if (_value(record.data['description'], '').isNotEmpty)
                      _value(record.data['description'], ''),
                  ].join(' • '),
                ),
                trailing: IconButton(
                  tooltip: 'Buka lokasi di Google Maps',
                  icon: const Icon(Icons.directions_outlined, color: forest),
                  onPressed: () => _openLocation(context, record.data),
                ),
              ),
          ],
        ),
      );
    },
  );

  static String _value(Object? value, String fallback) =>
      value is String && value.trim().isNotEmpty ? value.trim() : fallback;

  static Future<void> _openLocation(
    BuildContext context,
    Map<String, dynamic> data,
  ) async {
    final latitude = data['latitude']?.toString();
    final longitude = data['longitude']?.toString();
    final hasCoordinates =
        latitude != null &&
        longitude != null &&
        double.tryParse(latitude) != null &&
        double.tryParse(longitude) != null;
    final query = hasCoordinates
        ? '$latitude,$longitude'
        : _value(data['name'], 'Pasar Splendid Malang');
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': query,
    });
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      showInfo(
        context,
        'Peta tidak dapat dibuka',
        'Coba buka Google Maps di perangkatmu.',
      );
    }
  }
}

class _GoogleMapsKeyNotice extends StatelessWidget {
  const _GoogleMapsKeyNotice();

  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFFE9EEF3),
    alignment: Alignment.center,
    padding: const EdgeInsets.all(24),
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.map_outlined, color: Color(0xFF4285F4), size: 44),
        SizedBox(height: 10),
        Text(
          'Peta Google perlu API key',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        SizedBox(height: 5),
        Text(
          'Tambahkan GOOGLE_MAPS_API_KEY untuk menampilkan peta di sini.',
          textAlign: TextAlign.center,
          style: TextStyle(color: muted, fontSize: 11),
        ),
      ],
    ),
  );
}

>>>>>>> Stashed changes
class MapZone extends StatelessWidget {
  const MapZone({
    super.key,
    required this.letter,
    required this.title,
    required this.color,
    required this.selectedStall,
    required this.onTap,
    this.stallNumbers,
  });
  final String letter, title, selectedStall;
  final Color color;
  final ValueChanged<String> onTap;
  final List<String>? stallNumbers;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(7),
    decoration: BoxDecoration(
      color: Color.lerp(Colors.white, color, .07),
      border: Border.all(color: color, width: 1.4),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 11,
              backgroundColor: color,
              child: const Icon(Icons.pets, size: 12, color: Colors.white),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '$letter • $title',
                style: TextStyle(
                  fontSize: 9,
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          childAspectRatio: 1.18,
          children: List.generate(6, (i) {
            final stall = stallNumbers?[i] ?? '${i + 1}';
            final name = '$letter-$stall';
            final on = name == selectedStall;
            return InkWell(
              onTap: () => onTap(stall),
              borderRadius: BorderRadius.circular(4),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? color : Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  name,
                  style: TextStyle(
                    fontSize: 8,
                    color: on ? Colors.white : color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    ),
  );
}

class MapLegend extends StatelessWidget {
  const MapLegend({super.key, required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(color: muted, fontSize: 8)),
    ],
  );
}

class _MapImageFallback extends StatelessWidget {
  const _MapImageFallback();

  @override
  Widget build(BuildContext context) => Container(
    height: 112,
    width: double.infinity,
    color: const Color(0xFFE8F3E9),
    alignment: Alignment.center,
    child: const Icon(Icons.image_not_supported_outlined, color: forest),
  );
}

class MapSelectedCard extends StatelessWidget {
  const MapSelectedCard({
    super.key,
    required this.sector,
    required this.onOpen,
    required this.onRoute,
  });
  final MarketSector sector;
  final VoidCallback onOpen, onRoute;
  @override
  Widget build(BuildContext context) {
    final image =
        sector.image.startsWith('http://') ||
            sector.image.startsWith('https://')
        ? Image.network(
            sector.image,
            height: 112,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const _MapImageFallback(),
          )
        : Image.asset(
            sector.image,
            height: 112,
            width: double.infinity,
            fit: BoxFit.cover,
          );
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F3E9),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    '${sector.category.toUpperCase()} • ${sector.zone}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: forest,
                      fontWeight: FontWeight.w700,
                      fontSize: 8,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Buka sekarang',
                style: TextStyle(fontSize: 9, color: forest),
              ),
            ],
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: onOpen,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: image,
            ),
          ),
          const SizedBox(height: 9),
          InkWell(
            onTap: onOpen,
            child: Text(
              sector.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            sector.detail,
            style: const TextStyle(color: muted, height: 1.45, fontSize: 11),
          ),
          Padding(
            padding: EdgeInsets.only(top: 8, bottom: 10),
            child: Row(
              children: [
                Icon(Icons.directions_walk, color: forest, size: 16),
                SizedBox(width: 5),
                Expanded(
                  child: Text(
                    '${sector.count} • ${sector.zone}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: muted, fontSize: 9),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 36,
            child: FilledButton.icon(
              onPressed: onRoute,
              icon: const Icon(Icons.navigation, size: 16),
              label: const Text(
                'Petunjuk Rute',
                style: TextStyle(fontSize: 10),
              ),
              style: FilledButton.styleFrom(backgroundColor: forest),
            ),
          ),
        ],
      ),
    );
  }
}
