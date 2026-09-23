/// Spacing scale for consistent layout throughout the app.
class AppSpacing {
  const AppSpacing._();
  
  // Extra Small - tiny gaps, icon padding
  static const double xs = 4.0;
  
  // Small - internal card padding, small gaps
  static const double sm = 8.0;
  
  // Medium - standard gap
  static const double md = 12.0;
  
  // Base - default card margin, standard spacing
  static const double base = 16.0;
  
  // Large - screen padding
  static const double lg = 20.0;
  
  // Extra Large - section separator
  static const double xl = 24.0;
  
  // Double XL - major section break
  static const double x2xl = 32.0;
  
  // Triple XL - hero element spacing
  static const double x3xl = 40.0;
  
  // Button padding horizontal
  static const double buttonPaddingHorizontal = 32.0;
  
  // Button padding vertical
  static const double buttonPaddingVertical = 16.0;
  
  // Card radius
  static const double cardRadius = 20.0;
  
  // Button radius
  static const double buttonRadius = 16.0;
  
  // Pill toggle radius (full pill)
  static const double pillRadius = 999.0;

  // Pill toggle height
  static const double pillToggleHeight = 40.0;

  // FAB size
  static const double fabSize = 56.0;
  
  // Circle avatar radius
  static const double circleRadius = 999.0;
  
  // Get all spacing values as a map
  static Map<String, double> get all => {
    'xs': xs,
    'sm': sm,
    'md': md,
    'base': base,
    'lg': lg,
    'xl': xl,
    'x2xl': x2xl,
    'x3xl': x3xl,
  };
}
