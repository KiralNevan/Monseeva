/// Kontrak API sinkronisasi. Implementasi nyata memakai Supabase; test
/// memakai fake in-memory.
abstract class SyncApi {
  Future<List<Map<String, dynamic>>> fetchCategories();

  Future<List<Map<String, dynamic>>> fetchTransactions();

  Future<List<Map<String, dynamic>>> fetchBudgets();

  Future<List<Map<String, dynamic>>> fetchGoals();

  Future<void> upsertCategories(List<Map<String, dynamic>> rows);

  Future<void> upsertTransactions(List<Map<String, dynamic>> rows);

  Future<void> upsertBudgets(List<Map<String, dynamic>> rows);

  Future<void> upsertGoals(List<Map<String, dynamic>> rows);
}

/// Dilempar kalau operasi sync dipanggil tanpa sesi login.
class SyncAuthRequired implements Exception {
  const SyncAuthRequired();

  @override
  String toString() => 'Login diperlukan untuk sinkronisasi.';
}
