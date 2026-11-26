
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/merchant.dart';

const _sampleMerchants = [
  Merchant(
    name: 'Harbour Stock Supply',
    address: 'Victoria Island, Lagos',
    latitude: 6.4281,
    longitude: 3.4219,
  ),
  Merchant(
    name: 'Marina Wholesale',
    address: 'Lagos Island, Lagos',
    latitude: 6.4490,
    longitude: 3.3895,
  ),
];

class MerchantMapScreen extends StatelessWidget {
  const MerchantMapScreen({super.key});

  void _showMerchantDetails(BuildContext context, Merchant merchant) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.storefront),
          title: Text(merchant.name),
          subtitle: Text(merchant.address),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Merchant map')),
      body: FlutterMap(
        options: const MapOptions(
          initialCenter: LatLng(6.4390, 3.4057),
          initialZoom: 12,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.inventory_tracker',
          ),
          MarkerLayer(
            markers: [
              for (final merchant in _sampleMerchants)
                Marker(
                  point: LatLng(merchant.latitude, merchant.longitude),
                  width: 48,
                  height: 48,
                  child: IconButton(
                    tooltip: merchant.name,
                    icon: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 32,
                    ),
                    onPressed: () => _showMerchantDetails(context, merchant),
                  ),
                ),
            ],
          ),
          const SimpleAttributionWidget(
            source: Text('OpenStreetMap contributors'),
          ),
        ],
      ),
    );
  }
}