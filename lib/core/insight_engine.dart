import 'package:flutter/material.dart';

import '../data/models.dart';
import 'summary_providers.dart';
import 'theme/app_colors.dart';
import 'utils/rupiah_formatter.dart';

/// Nada (tone) sebuah insight — menentukan warna & ikon di kartu.
enum InsightTone {
  /// Informasi netral / positif.
  positive,

  /// Perlu perhatian (mendekati batas).
  warning,

  /// Kondisi bahaya (over budget / boros).
  danger,
}

/// Satu insight otomatis yang siap ditampilkan di dashboard.
///
/// Murni data + presentasi ringan (ikon & tone), tidak menyentuh DB
/// sehingga mudah diuji tanpa database.
class Insight {
  final String title;
  final String message;
  final InsightTone tone;
  final IconData icon;

  const Insight({
    required this.title,
    required this.message,
    required this.tone,
    required this.icon,
  });
}

/// Mesin pembuat insight otomatis dari data keuangan pengguna.
///
/// Aturan sengaja dibuat deterministik & sederhana agar mudah dipahami
/// mahasiswa dan mudah diuji. Semua teks memakai Bahasa Indonesia.
class InsightEngine {
  const InsightEngine._();

  /// Menghasilkan daftar insight, diurutkan dari yang paling penting.
  ///
  /// [summary] ringkasan bulan terpilih, [budgets] status budget bulan
  /// terpilih, [transactions] SEMUA transaksi (untuk menghitung bulan lalu),
  /// [key] bulan yang dipilih.
  static List<Insight> generate({
    required MonthSummary summary,
    required List<BudgetStatus> budgets,
    required List<Transaction> transactions,
    required MonthKey key,
    DateTime? now,
  }) {
    final List<Insight> result = <Insight>[];
    final DateTime ref = now ?? DateTime.now();

    // 1. Tidak ada aktivitas sama sekali.
    if (summary.income == 0 && summary.expense == 0) {
      return const <Insight>[
        Insight(
          title: 'Belum ada catatan bulan ini',
          message:
              'Yuk mulai catat pemasukan & pengeluaranmu lewat tombol + di '
              'tengah bawah.',
          tone: InsightTone.positive,
          icon: Icons.emoji_events_outlined,
        ),
      ];
    }

    // 2. Over budget paling parah (prioritas tertinggi).
    final List<BudgetStatus> over =
        budgets.where((BudgetStatus b) => b.isOver).toList();
    if (over.isNotEmpty) {
      final BudgetStatus worst = over.first; // sudah diurutkan menurun
      result.add(
        Insight(
          title: 'Budget ${worst.category.name} lewat batas',
          message:
              'Kamu sudah belanja ${RupiahFormatter.format(worst.spent)} dari '
              'budget ${RupiahFormatter.format(worst.limit)} '
              '(${worst.percent}%). Coba tahan dulu ya.',
          tone: InsightTone.danger,
          icon: Icons.warning_amber_rounded,
        ),
      );
    }

    // 3. Budget hampir habis (>= 80%).
    final List<BudgetStatus> warning = budgets
        .where((BudgetStatus b) => b.isWarning)
        .toList();
    if (warning.isNotEmpty) {
      final BudgetStatus w = warning.first;
      result.add(
        Insight(
          title: 'Budget ${w.category.name} hampir habis',
          message:
              'Sudah terpakai ${w.percent}%. Sisa '
              '${RupiahFormatter.format(w.remaining)} untuk bulan ini.',
          tone: InsightTone.warning,
          icon: Icons.timelapse_outlined,
        ),
      );
    }

    // 4. Pengeluaran melebihi pemasukan (saldo minus).
    if (summary.balance < 0) {
      result.add(
        Insight(
          title: 'Pengeluaran lebih besar dari pemasukan',
          message:
              'Kamu defisit ${RupiahFormatter.format(summary.balance.abs())} '
              'bulan ini. Perlu rem pengeluaran.',
          tone: InsightTone.danger,
          icon: Icons.trending_down_rounded,
        ),
      );
    } else if (summary.income > 0 && summary.percentUsed >= 0.8) {
      // 5. Sudah pakai >= 80% pemasukan.
      result.add(
        Insight(
          title: 'Uangmu sudah terpakai ${(summary.percentUsed * 100).round()}%',
          message:
              'Dari pemasukan ${RupiahFormatter.format(summary.income)}. '
              'Sisanya ${RupiahFormatter.format(summary.balance)} — '
              'hemat untuk sisa bulan.',
          tone: InsightTone.warning,
          icon: Icons.pie_chart_outline,
        ),
      );
    }

    // 6. Kategori paling boros bulan ini.
    final Map<String, int> spentByCat = <String, int>{};
    for (final Transaction t in transactions) {
      if (t.type != 'expense') continue;
      if (t.date.year != key.year || t.date.month != key.month) continue;
      spentByCat[t.categoryId] = (spentByCat[t.categoryId] ?? 0) + t.amount;
    }
    if (spentByCat.isNotEmpty) {
      final MapEntry<String, int> top = spentByCat.entries.reduce(
        (MapEntry<String, int> a, MapEntry<String, int> b) =>
            a.value >= b.value ? a : b,
      );
      final int share = summary.expense > 0
          ? ((top.value / summary.expense) * 100).round()
          : 0;
      result.add(
        Insight(
          title: 'Kategori paling boros',
          message:
              'Pengeluaran terbesarmu ${RupiahFormatter.format(top.value)} '
              '($share% dari total keluar) bulan ini.',
          tone: InsightTone.positive,
          icon: Icons.local_fire_department_outlined,
        ),
      );
    }

    // 7. Perbandingan dengan bulan lalu.
    final DateTime prevMonth = DateTime(key.year, key.month - 1, 1);
    int prevExpense = 0;
    bool hasPrev = false;
    for (final Transaction t in transactions) {
      if (t.type != 'expense') continue;
      if (t.date.year != prevMonth.year || t.date.month != prevMonth.month) {
        continue;
      }
      prevExpense += t.amount;
      hasPrev = true;
    }
    if (hasPrev && prevExpense > 0) {
      final int diff = summary.expense - prevExpense;
      final int pct = ((diff.abs() / prevExpense) * 100).round();
      if (diff > 0) {
        result.add(
          Insight(
            title: 'Lebih boros dari bulan lalu',
            message:
                'Pengeluaran naik ${RupiahFormatter.format(diff)} ($pct%) '
                'dibanding bulan lalu.',
            tone: InsightTone.warning,
            icon: Icons.trending_up_rounded,
          ),
        );
      } else if (diff < 0) {
        result.add(
          Insight(
            title: 'Lebih hemat dari bulan lalu',
            message:
                'Pengeluaran turun ${RupiahFormatter.format(diff.abs())} '
                '($pct%). Pertahankan!',
            tone: InsightTone.positive,
            icon: Icons.trending_down_rounded,
          ),
        );
      }
    }

    // 8. Uang aman hari ini (hanya untuk bulan berjalan & saldo positif).
    final bool isCurrentMonth =
        ref.year == key.year && ref.month == key.month;
    if (isCurrentMonth && summary.dailySafe > 0) {
      result.add(
        Insight(
          title: 'Uang aman hari ini',
          message:
              'Kamu bisa pakai sampai ${RupiahFormatter.format(summary.dailySafe)} '
              'per hari agar aman sampai akhir bulan.',
          tone: InsightTone.positive,
          icon: Icons.savings_outlined,
        ),
      );
    }

    return result;
  }

  /// Warna yang sesuai dengan tone insight.
  static Color colorFor(InsightTone tone) {
    switch (tone) {
      case InsightTone.positive:
        return AppColors.incomeGreen;
      case InsightTone.warning:
        return AppColors.warningOrange;
      case InsightTone.danger:
        return AppColors.dangerRed;
    }
  }
}
