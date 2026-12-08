import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/database/app_database.dart';
import '../data/models.dart';
import '../data/repositories/backup_repository.dart';
import '../data/repositories/budget_repository.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/goal_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/transaction_repository.dart';
import 'backend/auth_service.dart';
import 'backend/backend_config.dart';
import 'backend/supabase_sync_api.dart';
import 'backend/sync_service.dart';

/// Single instance database.
final Provider<AppDatabase> databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

/// Auth service. Nonaktif kalau Supabase tidak dikonfigurasi.
final Provider<AuthService> authServiceProvider = Provider<AuthService>((ref) {
  if (!BackendConfig.isAvailable) return const DisabledAuthService();
  return SupabaseAuthService(Supabase.instance.client);
});

/// User yang sedang login (null = mode lokal).
final StreamProvider<AppUser?> authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authServiceProvider).authStateChanges,
);

/// Apakah build ini punya konfigurasi backend.
final Provider<bool> backendConfiguredProvider = Provider<bool>((ref) {
  return ref.watch(authServiceProvider).isConfigured;
});

/// Apakah build ini punya konfigurasi backend yang siap dipakai.
final Provider<bool> backendAvailableProvider = Provider<bool>((ref) {
  return ref.watch(authServiceProvider).isConfigured;
});

/// Nama panggilan untuk sapaan dashboard.
final Provider<String> userNameProvider = Provider<String>((ref) {
  final AppUser? user = ref.watch(authStateProvider).valueOrNull;
  return user?.name.trim() ?? '';
});

/// Service sync (null kalau backend tidak aktif).
final Provider<SyncService?> syncServiceProvider =
    Provider<SyncService?>((ref) {
  if (!BackendConfig.isAvailable) return null;
  return SyncService(
    db: ref.watch(databaseProvider),
    api: SupabaseSyncApi(Supabase.instance.client),
    settings: ref.watch(settingsRepositoryProvider),
  );
});

/// Repository transaksi.
final Provider<TransactionRepository> transactionRepositoryProvider =
    Provider<TransactionRepository>((ref) {
  return TransactionRepository(ref.watch(databaseProvider));
});

/// Repository kategori.
final Provider<CategoryRepository> categoryRepositoryProvider =
    Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(databaseProvider));
});

/// Repository budget.
final Provider<BudgetRepository> budgetRepositoryProvider =
    Provider<BudgetRepository>((ref) {
  return BudgetRepository(ref.watch(databaseProvider));
});

/// Repository goals.
final Provider<GoalRepository> goalRepositoryProvider =
    Provider<GoalRepository>((ref) {
  return GoalRepository(ref.watch(databaseProvider));
});

/// Repository pengaturan aplikasi.
final Provider<SettingsRepository> settingsRepositoryProvider =
    Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(databaseProvider));
});

/// Repository backup/restore seluruh data.
final Provider<BackupRepository> backupRepositoryProvider =
    Provider<BackupRepository>((ref) {
  return BackupRepository(ref.watch(databaseProvider));
});

/// Apakah user sudah pernah menyelesaikan onboarding.
///
/// Dibaca dari tabel settings supaya tidak muncul setiap app dibuka.
final StreamProvider<bool> onboardedProvider = StreamProvider<bool>((ref) {
  return ref
      .watch(settingsRepositoryProvider)
      .watch(SettingsRepository.keyOnboarded)
      .map((String? value) => value == 'true');
});

/// Aksi bootstrap saat user menekan "Mulai".
/// Di aplikasi asli: seed kategori default ke database.
/// Di web (preview): di-override jadi no-op.
final Provider<Future<void> Function()> bootstrapProvider =
    Provider<Future<void> Function()>((ref) {
  return () async {
    final CategoryRepository categories = ref.read(categoryRepositoryProvider);
    final BudgetRepository budgets = ref.read(budgetRepositoryProvider);
    await categories.seedDefaultsIfEmpty();
    await categories.normalizeDefaultCategoryIds();
    await budgets.normalizeBudgetIds();
  };
});

/// Daftar kategori aktif (untuk pilihan input & budget).
final StreamProvider<List<Category>> categoriesProvider =
    StreamProvider<List<Category>>((ref) {
  return ref
      .watch(categoryRepositoryProvider)
      .watchAll()
      .map((List<CategoryRow> rows) => rows.map(_mapCategory).toList());
});

/// Daftar semua kategori, termasuk yang diarsipkan.
///
/// Dipakai untuk menampilkan nama/warna transaksi lama dan budget lama agar
/// tidak berubah menjadi "Lainnya" saat kategorinya diarsipkan.
final StreamProvider<List<Category>> allCategoriesProvider =
    StreamProvider<List<Category>>((ref) {
  return ref
      .watch(categoryRepositoryProvider)
      .watchAll(includeArchived: true)
      .map((List<CategoryRow> rows) => rows.map(_mapCategory).toList());
});

/// Semua transaksi (untuk dashboard & riwayat).
final StreamProvider<List<Transaction>> allTransactionsProvider =
    StreamProvider<List<Transaction>>((ref) {
  return ref
      .watch(transactionRepositoryProvider)
      .watchAll()
      .map((List<TransactionRow> rows) => rows.map(_mapTransaction).toList());
});

/// Semua budget (untuk dashboard & layar budget).
final StreamProvider<List<Budget>> allBudgetsProvider =
    StreamProvider<List<Budget>>((ref) {
  return ref
      .watch(budgetRepositoryProvider)
      .watchAll()
      .map((List<BudgetRow> rows) => rows.map(_mapBudget).toList());
});

/// Semua goal (untuk layar goals).
final StreamProvider<List<Goal>> allGoalsProvider =
    StreamProvider<List<Goal>>((ref) {
  return ref
      .watch(goalRepositoryProvider)
      .watchAll()
      .map((List<GoalRow> rows) => rows.map(_mapGoal).toList());
});

// ---- Mapper dari baris Drift ke model UI ----

Category _mapCategory(CategoryRow r) => Category(
      id: r.id,
      name: r.name,
      icon: r.icon,
      color: r.color,
      type: r.type,
      isDefault: r.isDefault,
      isArchived: r.isArchived,
      createdAt: r.createdAt,
    );

Transaction _mapTransaction(TransactionRow r) => Transaction(
      id: r.id,
      type: r.type,
      amount: r.amount,
      categoryId: r.categoryId,
      note: r.note,
      date: r.date,
      createdAt: r.createdAt,
      syncStatus: r.syncStatus,
    );

Budget _mapBudget(BudgetRow r) => Budget(
      id: r.id,
      categoryId: r.categoryId,
      amount: r.amount,
      year: r.year,
      month: r.month,
    );

Goal _mapGoal(GoalRow r) => Goal(
      id: r.id,
      name: r.name,
      targetAmount: r.targetAmount,
      savedAmount: r.savedAmount,
      deadline: r.deadline,
      icon: r.icon,
      color: r.color,
      createdAt: r.createdAt,
    );
