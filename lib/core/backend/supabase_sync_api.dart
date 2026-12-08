import 'package:supabase_flutter/supabase_flutter.dart';

import 'sync_api.dart';

/// Implementasi [SyncApi] di atas Supabase Postgres.
class SupabaseSyncApi implements SyncApi {
  SupabaseSyncApi(this._client);

  final SupabaseClient _client;

  static const int _pageSize = 1000;
  static const int _upsertChunk = 500;

  @override
  Future<List<Map<String, dynamic>>> fetchCategories() => _fetch('categories');

  @override
  Future<List<Map<String, dynamic>>> fetchTransactions() =>
      _fetch('transactions');

  @override
  Future<List<Map<String, dynamic>>> fetchBudgets() => _fetch('budgets');

  @override
  Future<List<Map<String, dynamic>>> fetchGoals() => _fetch('goals');

  @override
  Future<void> upsertCategories(List<Map<String, dynamic>> rows) =>
      _upsert('categories', rows);

  @override
  Future<void> upsertTransactions(List<Map<String, dynamic>> rows) =>
      _upsert('transactions', rows);

  @override
  Future<void> upsertBudgets(List<Map<String, dynamic>> rows) =>
      _upsert('budgets', rows);

  @override
  Future<void> upsertGoals(List<Map<String, dynamic>> rows) =>
      _upsert('goals', rows);

  Future<List<Map<String, dynamic>>> _fetch(String table) async {
    final List<Map<String, dynamic>> result = <Map<String, dynamic>>[];
    int offset = 0;

    while (true) {
      final List<dynamic> page = await _client
          .from(table)
          .select()
          .order('updated_at', ascending: true)
          .range(offset, offset + _pageSize - 1);

      result.addAll(
        page.map(
          (dynamic row) => Map<String, dynamic>.from(row as Map),
        ),
      );
      if (page.length < _pageSize) break;
      offset += _pageSize;
    }
    return result;
  }

  Future<void> _upsert(String table, List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) return;
    final User? user = _client.auth.currentUser;
    if (user == null) throw const SyncAuthRequired();

    final List<Map<String, dynamic>> withUser = rows
        .map(
          (Map<String, dynamic> row) => <String, dynamic>{
            ...row,
            'user_id': user.id,
          },
        )
        .toList();

    for (int i = 0; i < withUser.length; i += _upsertChunk) {
      final int end = (i + _upsertChunk).clamp(0, withUser.length);
      await _client.from(table).upsert(withUser.sublist(i, end));
    }
  }
}
