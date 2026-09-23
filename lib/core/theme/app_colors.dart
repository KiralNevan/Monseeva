import 'package:flutter/material.dart';

/// Core color system for Monseeva app.
/// 
/// Primary colors: Blue calm (#4C6FFF)
/// Accent gradients: Green (#3FB984) → Pink (#F0679E) → Purple (#9B6DFF)
class AppColors {
  const AppColors._();

  // Base Colors
  static const primary = Color(0xFF4C6FFF);       // Biru santai
  static const primaryLight = Color(0xFFE8EDFF);  // Primary soft
  
  // Background & Surface
  static const background = Color(0xFFF5F7FB);    // Off-white kebiruan
  static const surface = Color(0xFFFFFFFF);       // Kartu putih
  
  // Text Colors
  static const textPrimary = Color(0xFF16181D);   // Teks utama gelap
  static const textSecondary = Color(0xFF8A90A2); // Teks sekunder abu-abu
  
  // Borders
  static const borderLight = Color(0xFFECEEF4);   // Border halus

  // Dark mode palette
  static const darkBackground = Color(0xFF12141A); // Latar gelap
  static const darkSurface = Color(0xFF1C1F27);    // Kartu gelap
  static const darkBorder = Color(0xFF2A2E38);      // Border gelap
  static const darkTextPrimary = Color(0xFFF3F4F8); // Teks utama terang
  static const darkTextSecondary = Color(0xFF9BA1B0); // Teks sekunder
  
  // Gradient Colors
  static const gradientStart = Color(0xFF3FB984); // Hijau untuk gradient
  static const gradientMid = Color(0xFFF0679E);   // Pink (mid point)
  static const gradientEnd = Color(0xFF9B6DFF);   // Ungu untuk gradient
  
  // Semantic Colors
  static const incomeGreen = Color(0xFF3FB984);   // Pemasukan/hemat
  static const expensePink = Color(0xFFF0679E);   // Pengeluaran/biaya
  static const trendGoodGreen = Color(0xFF3FA672);// Tren naik = baik
  static const trendBadRed = Color(0xFFE07A5F);   // Tren naik = boros
  static const warningOrange = Color(0xFFF59E0B); // Warning budget >80%
  static const dangerRed = Color(0xFFEF4444);     // Danger budget >100%
  
  // Category Colors (9 categories default)
  static const categoryFood = Color(0xFFF2B84B);  // Makan/Minum - oranye
  static const categoryTransport = Color(0xFF4C6FFF); // Transport - biru
  static const categoryHousing = Color(0xFF8B7CF6); // Kos/Kontrakan - ungu
  static const categoryData = Color(0xFF3FB984);  // Kuota/Internet - hijau
  static const categoryEducation = Color(0xFFF0679E); // Kebutuhan Kuliah - pink
  static const categorySocial = Color(0xFFE07A5F);// Nongkrong - peach
  static const categoryLaundry = Color(0xFF4CC9F0); // Laundry - cyan
  static const categoryHealth = Color(0xFF1DD1A1);// Kesehatan - teal
  static const categoryOther = Color(0xFF9CA3AF); // Lain-lain - abu-abu
  
  // Get category color by name
  static Color getCategoryColor(String categoryName) {
    final lowerName = categoryName.toLowerCase();
    if (lowerName.contains('makan') || lowerName.contains('minum')) return categoryFood;
    if (lowerName.contains('transport') || lowerName.contains('ojek') || lowerName.contains('taksi')) return categoryTransport;
    if (lowerName.contains('kos') || lowerName.contains('kontrak')) return categoryHousing;
    if (lowerName.contains('kuota') || lowerName.contains('internet')) return categoryData;
    if (lowerName.contains('kuliah') || lowerName.contains('tugas') || lowerName.contains('buku')) return categoryEducation;
    if (lowerName.contains('nongkrong') || lowerName.contains('jajan') || lowerName.contains('kopi')) return categorySocial;
    if (lowerName.contains('laundry')) return categoryLaundry;
    if (lowerName.contains('sehat') || lowerName.contains('obat') || lowerName.contains('kesehatan')) return categoryHealth;
    return categoryOther;
  }
  
  // Utility: Get all preset category colors
  static List<Color> get presetCategoryColors => [
    categoryFood,
    categoryTransport,
    categoryHousing,
    categoryData,
    categoryEducation,
    categorySocial,
    categoryLaundry,
    categoryHealth,
    categoryOther,
  ];
}
