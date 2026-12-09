import 'package:flutter/material.dart';
import 'package:pasar_splindid_app/core/widgets/shared_widgets.dart';
import 'package:pasar_splindid_app/features/market/presentation/pages/market_screen.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const _sectors = <_SectorShortcutData>[
    _SectorShortcutData(
      title: 'Burung',
      tag: 'Kicau & unggas',
      description: 'Burung dan perlengkapan perawatannya.',
      image: 'assets/images/birds.png',
      category: 'Burung',
    ),
    _SectorShortcutData(
      title: 'Ikan Hias',
      tag: 'Akuatik',
      description: 'Ikan hias dan kebutuhan akuarium.',
      image: 'assets/images/koi.png',
      category: 'Ikan Hias',
    ),
    _SectorShortcutData(
      title: 'Bunga & Tanaman',
      tag: 'Botani',
      description: 'Bunga segar dan tanaman hias.',
      image: 'assets/images/flowers.png',
      category: 'Bunga',
    ),
    _SectorShortcutData(
      title: 'Hewan Peliharaan',
      tag: 'Sahabat rumah',
      description: 'Hewan peliharaan dan perlengkapannya.',
      image: 'assets/images/rabbit.png',
      category: 'Hewan',
    ),
  ];

  @override
  Widget build(BuildContext context) => PageBody(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
    background: canvas,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Image.asset(
              'assets/images/market_hero.png',
              width: double.infinity,
              height: 150,
              fit: BoxFit.cover,
            ),
            Container(height: 150, color: Colors.black.withValues(alpha: .49)),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: .36),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Text(
                      'PASAR FLORA DAN FAUNA MALANG',
                      style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Pasar Splendid Malang',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 22),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Temukan flora, fauna, dan cerita baru\ndi jantung Kota Malang.',
                    style: TextStyle(color: Color(0xFFEAF1E9), fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      const Row(
        children: [
          Expanded(child: StatCard(icon: Icons.access_time, label: 'Jam Operasional', value: '07:00–17:00')),
          SizedBox(width: 10),
          Expanded(child: StatCard(icon: Icons.grid_view_rounded, label: 'Sektor', value: '4 kategori')),
        ],
      ),
      const SizedBox(height: 18),
      Row(
        children: [
          Container(
            width: 3,
            height: 18,
            decoration: BoxDecoration(color: forest, borderRadius: BorderRadius.circular(3)),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('Akses cepat', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          ),
          TextButton.icon(
            onPressed: () => openPage(context, const MarketPage()),
            icon: const Icon(Icons.arrow_forward, size: 16),
            label: const Text('Semua sektor'),
            style: TextButton.styleFrom(foregroundColor: forest, visualDensity: VisualDensity.compact),
          ),
        ],
      ),
      const SizedBox(height: 4),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 560 ? 4 : 2;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _sectors.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: columns == 4 ? 1.05 : 1.24,
            ),
            itemBuilder: (context, index) => SectorTile(data: _sectors[index]),
          );
        },
      ),
    ],
  );
}

class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    height: 65,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
    child: Row(
      children: [
        Container(
          width: 31,
          height: 31,
          decoration: BoxDecoration(color: const Color(0xFFEAF3EB), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: forest, size: 19),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 9, color: muted)),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class SectorTile extends StatelessWidget {
  const SectorTile({super.key, required this.data});

  final _SectorShortcutData data;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => openPage(context, SectorPage(category: data.category)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(data.image, fit: BoxFit.cover),
                Positioned(
                  left: 9,
                  top: 9,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                    child: Text(data.tag, style: const TextStyle(fontSize: 9, color: forest, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 7, 8, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(data.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12))),
                      const Icon(Icons.arrow_forward_ios, color: forest, size: 12),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Expanded(child: Text(data.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: muted, height: 1.2, fontSize: 10))),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SectorShortcutData {
  const _SectorShortcutData({
    required this.title,
    required this.tag,
    required this.description,
    required this.image,
    required this.category,
  });

  final String title;
  final String tag;
  final String description;
  final String image;
  final String category;
}
