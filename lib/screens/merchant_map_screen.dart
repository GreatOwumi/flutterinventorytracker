import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';

import '../database/supabase_merchant_repository.dart';
import '../models/merchant.dart';

const _sampleMerchants = [
  Merchant(
    id: 'sample-harbour',
    name: 'Harbour Stock Supply',
    address: 'Victoria Island, Lagos',
    latitude: 6.4281,
    longitude: 3.4219,
  ),
  Merchant(
    id: 'sample-marina',
    name: 'Marina Wholesale',
    address: 'Lagos Island, Lagos',
    latitude: 6.4490,
    longitude: 3.3895,
  ),
];

class MerchantMapScreen extends StatefulWidget {
  const MerchantMapScreen({super.key, this.repository});

  final SupabaseMerchantRepository? repository;

  @override
  State<MerchantMapScreen> createState() => _MerchantMapScreenState();
}

class _MerchantMapScreenState extends State<MerchantMapScreen> {
  late Future<List<Merchant>> _merchants =
      widget.repository?.list() ?? Future.value(_sampleMerchants);

  void _reload() => setState(() => _merchants = widget.repository!.list());

  Future<void> _addMerchant() async {
    final saved = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: false,
      builder: (_) => _AddMerchantDialog(repository: widget.repository!),
    );
    if (mounted && saved == true) _reload();
  }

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
    final cloudMode = widget.repository != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Merchant map'),
        actions: [
          if (cloudMode)
            IconButton(
              tooltip: 'Add merchant',
              icon: const Icon(Icons.add_location_alt_outlined),
              onPressed: _addMerchant,
            ),
        ],
      ),
      body: FutureBuilder<List<Merchant>>(
        future: _merchants,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load merchants.'),
                  TextButton(onPressed: _reload, child: const Text('Retry')),
                ],
              ),
            );
          }
          final merchants = snapshot.requireData;
          if (merchants.isEmpty) {
            return const Center(child: Text('Add a merchant to see it here.'));
          }
          return FlutterMap(
            options: MapOptions(
              initialCenter: cloudMode
                  ? LatLng(merchants.first.latitude, merchants.first.longitude)
                  : const LatLng(6.4390, 3.4057),
              initialZoom: 12,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.inventory_tracker',
              ),
              MarkerLayer(
                markers: [
                  for (final merchant in merchants)
                    Marker(
                      key: ValueKey(merchant.id),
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
                        onPressed: () =>
                            _showMerchantDetails(context, merchant),
                      ),
                    ),
                ],
              ),
              const SimpleAttributionWidget(
                source: Text('OpenStreetMap contributors'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AddMerchantDialog extends StatefulWidget {
  const _AddMerchantDialog({required this.repository});

  final SupabaseMerchantRepository repository;

  @override
  State<_AddMerchantDialog> createState() => _AddMerchantDialogState();
}

class _AddMerchantDialogState extends State<_AddMerchantDialog> {
  final _form = GlobalKey<FormState>();
  String _name = '';
  String _address = '';
  double _latitude = 0;
  double _longitude = 0;
  Merchant? _pending;
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    _form.currentState!.save();
    final previous = _pending;
    final merchant =
        previous != null &&
            (
                  previous.name,
                  previous.address,
                  previous.latitude,
                  previous.longitude,
                ) ==
                (_name, _address, _latitude, _longitude)
        ? previous
        : Merchant(
            id: const Uuid().v4(),
            name: _name,
            address: _address,
            latitude: _latitude,
            longitude: _longitude,
          );
    _pending = merchant;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.repository.add(merchant);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Could not save the merchant. Try again.';
      });
    }
  }

  Widget _textField(String label, ValueChanged<String> onSaved) =>
      TextFormField(
        enabled: !_saving,
        decoration: InputDecoration(labelText: label),
        validator: (value) => value!.trim().isEmpty ? 'Required' : null,
        onSaved: (value) => onSaved(value!.trim()),
      );

  Widget _coordinateField(
    String label,
    int limit,
    ValueChanged<double> onSaved,
  ) => TextFormField(
    enabled: !_saving,
    decoration: InputDecoration(labelText: label),
    keyboardType: const TextInputType.numberWithOptions(
      signed: true,
      decimal: true,
    ),
    validator: (value) {
      final number = double.tryParse(value!.trim());
      if (number == null || !number.isFinite || number.abs() > limit) {
        return 'Enter a number from -$limit to $limit';
      }
      return null;
    },
    onSaved: (value) => onSaved(double.parse(value!.trim())),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: const Text('Add merchant'),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _textField('Name', (value) => _name = value),
            _textField('Address', (value) => _address = value),
            _coordinateField('Latitude', 90, (value) => _latitude = value),
            _coordinateField('Longitude', 180, (value) => _longitude = value),
            if (_error case final message?) Text(message),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving…' : 'Save'),
        ),
      ],
    ),
  );
}
