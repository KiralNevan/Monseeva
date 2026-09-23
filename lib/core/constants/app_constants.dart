/// App-wide constants for Monseeva.
class AppConstants {
  const AppConstants._();
  
  // Database
  static const String dbName = 'monseeva.db';
  static const int dbVersion = 1;
  
  // App Metadata
  static const String appName = 'Monseeva';
  static const String appVersion = '1.0.0';
  
  // Storage Keys (SharedPreferences-like)
  static const String keyOnboardingDone = 'onboarding_done';
  static const String keyMonthlyBudget = 'monthly_budget';
  static const String keyCurrency = 'currency';
  static const String keyLocale = 'locale';
  static const String keyNotificationEnabled = 'notification_enabled';
  static const String keyNotificationHour = 'notification_hour';
  static const String keyThemeMode = 'theme_mode';
  
  // Transaction Types
  static const String typeIncome = 'income';
  static const String typeExpense = 'expense';
  
  // Sync Status
  static const String syncStatusLocal = 'local';
  static const String syncStatusSynced = 'synced';
  static const String syncStatusPendingDelete = 'pendingDelete';
  
  // Default Category Names & Emojis
  static const Map<String, String> defaultCategories = {
    'Makan/Minum': '🍜',
    'Transport': '🚌',
    'Kos/Kontrakan': '🏠',
    'Kuota/Internet': '📱',
    'Kebutuhan Kuliah': '📚',
    'Nongkrong': '☕',
    'Laundry': '👕',
    'Kesehatan': '💊',
    'Lain-lain': '⚪',
  };
  
  // Preset Amounts (in Rupiah)
  static const List<int> presetAmounts = [5000, 10000, 20000, 50000];
  
  // Max Values
  static const int maxNoteLength = 100;
  static const int maxCategoryNameLength = 20;
  static const int maxAmount = 10000000000; // 10 billion Rupiah
  static const int minAmount = 1;
  static const int maxDigits = 15;
  
  // Date Range Defaults
  static const int yearsBackLimit = 10; // Allow transactions up to 10 years ago
  
  // Animation Duration
  static const Duration animationDuration = Duration(milliseconds: 200);
  
  // Floating Action Button Size
  static const double fabSize = 56.0;
  
  // Pill Toggle Height
  static const double pillToggleHeight = 40.0;
  
  // Metric Card Minimum Height
  static const double metricCardMinHeight = 120.0;
  
  // Donut Chart Diameter
  static const double donutChartDiameter = 120.0;
}
