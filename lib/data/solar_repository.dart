
import 'package:supabase_flutter/supabase_flutter.dart';

class SolarRepository {
  SolarRepository(this.client);

  final SupabaseClient client;

  // قراءة البيانات من جداول قاعدة البيانات
  Future<List<Map<String, dynamic>>> _readTable(
    String tableName,
  ) async {
    final response = await client
        .from(tableName)
        .select();

    return List<Map<String, dynamic>>.from(response);
  }

  // الشركات المصنعة
  Future<List<Map<String, dynamic>>> getCompanies() {
    return _readTable('companies');
  }

  // موديلات الأجهزة
  Future<List<Map<String, dynamic>>> getProductModels() {
    return _readTable('product_models');
  }

  // مصادر المعلومات الفنية
  Future<List<Map<String, dynamic>>> getSources() {
    return _readTable('sources');
  }

  // أكواد الأعطال
  Future<List<Map<String, dynamic>>> getFaultCodes() {
    return _readTable('fault_codes');
  }

  // قواعد توافق الإنفرترات والبطاريات
  Future<List<Map<String, dynamic>>> getCompatibilityRules() {
    return _readTable('compatibility_rules');
  }
}
