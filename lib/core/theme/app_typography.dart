import 'package:flutter/material.dart';

/// Typography system using Plus Jakarta Sans font family.
class AppTypography {
  const AppTypography._();

  /// Fallback font untuk render emoji (kategori memakai emoji sebagai ikon).
  /// Windows memakai "Segoe UI Emoji", Android/iOS punya fallback sendiri.
  static const List<String> _emojiFallback = <String>[
    'Segoe UI Emoji',
    'Noto Color Emoji',
    'Apple Color Emoji',
  ];
  
  // Hero Number - angka besar di hero card (40sp, bold)
  static const TextStyle heroNumber = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.bold,
    height: 1.1, // 44px line height
    letterSpacing: -0.5,
  );
  
  // Page Title - judul halaman (24sp, bold)
  static const TextStyle pageTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    height: 1.17, // 28px line height
  );
  
  // Card Title - subtitle/kartu header (16sp, semibold)
  static const TextStyle cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.25, // 20px line height
  );
  
  // Body - body text umum (14sp, regular)
  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    height: 1.43, // 20px line height
  );
  
  // Small Label - label kecil/caption (12sp, medium)
  static const TextStyle smallLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.33, // 16px line height
  );
  
  // Button Text - teks tombol (14sp, semibold)
  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.43,
    letterSpacing: 0.1,
  );
  
  // Trend Badge - badge persentase (12sp, medium)
  static const TextStyle trendBadge = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.33,
    letterSpacing: 0,
  );
  
  // Amount Display - tampilan nominal Rupiah
  static const TextStyle amountDisplay = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.2, // 24px line height
  );
  
  // Get full text theme with Plus Jakarta Sans
  static TextTheme get plusJakartaTextTheme => TextTheme(
    headlineLarge: pageTitle.copyWith(
      fontFamily: 'PlusJakartaSans',
      fontFamilyFallback: _emojiFallback,
    ),
    headlineMedium: cardTitle.copyWith(
      fontFamily: 'PlusJakartaSans',
      fontFamilyFallback: _emojiFallback,
    ),
    bodyLarge: body.copyWith(
      fontFamily: 'PlusJakartaSans',
      fontFamilyFallback: _emojiFallback,
    ),
    bodyMedium: body.copyWith(
      fontSize: 14,
      fontFamily: 'PlusJakartaSans',
      fontFamilyFallback: _emojiFallback,
    ),
    labelLarge: button.copyWith(
      fontFamily: 'PlusJakartaSans',
      fontFamilyFallback: _emojiFallback,
    ),
    titleLarge: cardTitle.copyWith(
      fontFamily: 'PlusJakartaSans',
      fontFamilyFallback: _emojiFallback,
    ),
  );
}
