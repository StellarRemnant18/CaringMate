import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/geoapify_config.dart';
import '../models/hospital_place.dart';

class HospitalDetailPage extends StatelessWidget {
  const HospitalDetailPage({super.key, required this.hospital});

  final HospitalPlace hospital;

  Future<void> _openDirections(BuildContext context) async {
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${hospital.latitude},${hospital.longitude}',
    });
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open a maps app.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final point = LatLng(hospital.latitude, hospital.longitude);
    return Scaffold(
      appBar: AppBar(title: const Text('Hospital details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 230,
              child: GeoapifyConfig.isConfigured
                  ? FlutterMap(
                      options: MapOptions(initialCenter: point, initialZoom: 14),
                      children: [
                        TileLayer(urlTemplate: GeoapifyConfig.mapTileTemplate, maxZoom: 20),
                        MarkerLayer(markers: [
                          Marker(
                            point: point,
                            width: 48,
                            height: 48,
                            child: const Icon(Icons.location_on_rounded, color: Color(0xFFE15B63), size: 42),
                          ),
                        ]),
                      ],
                    )
                  : const ColoredBox(
                      color: Color(0xFFE7EFED),
                      child: Center(child: Icon(Icons.map_outlined, size: 54, color: Colors.blueGrey)),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          Text(hospital.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 18),
              const SizedBox(width: 6),
              Expanded(child: Text(hospital.address.isEmpty ? 'Address not provided by the place listing' : hospital.address)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.near_me_outlined, size: 18),
              const SizedBox(width: 6),
              Text(hospital.distanceLabel),
            ],
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Place listing details', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text('Coordinates: ${hospital.latitude.toStringAsFixed(5)}, ${hospital.longitude.toStringAsFixed(5)}'),
                  const SizedBox(height: 5),
                  const Text('Hospital services, opening hours, and phone number were not provided in this search result.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () => _openDirections(context),
            icon: const Icon(Icons.directions_rounded),
            label: const Text('Open directions'),
          ),
          const SizedBox(height: 10),
          const Text(
            'Details come from the current Geoapify place result. Confirm services and availability with the facility before travelling.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.black54, height: 1.4),
          ),
        ],
      ),
    );
  }
}
