import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/merchant.dart';

class SupabaseMerchantRepository {
  const SupabaseMerchantRepository(this.client);

  final SupabaseClient client;

  Future<List<Merchant>> list() async {
    final rows = await client
        .from('merchants')
        .select('id,name,address,latitude,longitude')
        .order('name', ascending: true)
        .order('id', ascending: true);
    return rows.map(Merchant.fromMap).toList();
  }

  Future<void> add(Merchant merchant) async {
    await client
        .from('merchants')
        .upsert(
          {
            'id': merchant.id,
            'name': merchant.name,
            'address': merchant.address,
            'latitude': merchant.latitude,
            'longitude': merchant.longitude,
          },
          onConflict: 'id',
          ignoreDuplicates: true,
        );
  }
}
