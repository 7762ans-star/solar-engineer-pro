import 'package:supabase_flutter/supabase_flutter.dart';

class SolarRepository {
  SolarRepository(this.client);

  final SupabaseClient client;

  // RLS remains the security boundary. These calls intentionally do not bypass it.
  Future<List<Map<String, dynamic>>> getCompanies() =>
      _readTable('companies');

  Future<List<Map<String, dynamic>>> getModels() =>
      _readTable('product_models');

  Future<List<Map<String, dynamic>>> getFaultCodes() =>
      _readTable('fault_codes');

  Future<List<Map<String, dynamic>>> _readTable(String table) async {
    final rows = await client.from(table).select();
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }
}
