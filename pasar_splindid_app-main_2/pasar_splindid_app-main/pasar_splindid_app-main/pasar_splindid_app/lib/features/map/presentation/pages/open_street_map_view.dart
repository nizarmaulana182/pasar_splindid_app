import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

const _splendid = LatLng(-7.9772, 112.6312);

class OpenStreetMapView extends StatelessWidget {
  const OpenStreetMapView({super.key});

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      FlutterMap(
        options: const MapOptions(
          initialCenter: _splendid,
          initialZoom: 16,
          minZoom: 4,
          maxZoom: 19,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.pasar_splindid_app',
            maxNativeZoom: 19,
            keepBuffer: 2,
            panBuffer: 0,
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: _splendid,
                width: 180,
                height: 62,
                child: const _MarketMarker(),
              ),
            ],
          ),
        ],
      ),
      Positioned(
        right: 8,
        bottom: 8,
        child: Material(
          color: Colors.white.withValues(alpha: .92),
          borderRadius: BorderRadius.circular(5),
          child: InkWell(
            borderRadius: BorderRadius.circular(5),
            onTap: () => launchUrl(
              Uri.https('www.openstreetmap.org', '/copyright'),
              mode: LaunchMode.externalApplication,
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              child: Text(
                '© OpenStreetMap contributors',
                style: TextStyle(fontSize: 9, color: Color(0xFF34483A)),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _MarketMarker extends StatelessWidget {
  const _MarketMarker();

  @override
  Widget build(BuildContext context) => const Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(7)),
          boxShadow: [BoxShadow(color: Color(0x30000000), blurRadius: 6)],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Text(
            'Pasar Splendid',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      Icon(Icons.location_pin, color: Color(0xFF2D6A45), size: 30),
    ],
  );
}
