/// Pure conversion and GPA logic — no Flutter dependencies.
/// Keeping the maths here makes it testable in isolation.

enum UnitCategory { temperature, length, weight }

class Converter {
  // ---------- Temperature ----------
  static double celsiusToFahrenheit(double c) => c * 9 / 5 + 32;
  static double fahrenheitToCelsius(double f) => (f - 32) * 5 / 9;
  static double celsiusToKelvin(double c) => c + 273.15;
  static double kelvinToCelsius(double k) => k - 273.15;
  static double fahrenheitToKelvin(double f) =>
      celsiusToKelvin(fahrenheitToCelsius(f));
  static double kelvinToFahrenheit(double k) =>
      celsiusToFahrenheit(kelvinToCelsius(k));

  // ---------- Length ----------
  static double metersToFeet(double m) => m / 0.3048;
  static double feetToMeters(double ft) => ft * 0.3048;
  static double metersToCentimeters(double m) => m * 100;
  static double centimetersToMeters(double cm) => cm / 100;
  static double feetToCentimeters(double ft) =>
      metersToCentimeters(feetToMeters(ft));
  static double centimetersToFeet(double cm) =>
      metersToFeet(centimetersToMeters(cm));

  // ---------- Weight ----------
  static double kilogramsToPounds(double kg) => kg / 0.45359237;
  static double poundsToKilograms(double lb) => lb * 0.45359237;

  /// Convert [value] from [from] to [to] within [category].
  /// Returns null if the pair is unsupported.
  static double? convert({
    required UnitCategory category,
    required String from,
    required String to,
    required double value,
  }) {
    if (from == to) return value;
    switch (category) {
      case UnitCategory.temperature:
        if (from == '°C' && to == '°F') return celsiusToFahrenheit(value);
        if (from == '°F' && to == '°C') return fahrenheitToCelsius(value);
        if (from == '°C' && to == 'K') return celsiusToKelvin(value);
        if (from == 'K' && to == '°C') return kelvinToCelsius(value);
        if (from == '°F' && to == 'K') return fahrenheitToKelvin(value);
        if (from == 'K' && to == '°F') return kelvinToFahrenheit(value);
        return null;
      case UnitCategory.length:
        if (from == 'm' && to == 'ft') return metersToFeet(value);
        if (from == 'ft' && to == 'm') return feetToMeters(value);
        if (from == 'm' && to == 'cm') return metersToCentimeters(value);
        if (from == 'cm' && to == 'm') return centimetersToMeters(value);
        if (from == 'ft' && to == 'cm') return feetToCentimeters(value);
        if (from == 'cm' && to == 'ft') return centimetersToFeet(value);
        return null;
      case UnitCategory.weight:
        if (from == 'kg' && to == 'lb') return kilogramsToPounds(value);
        if (from == 'lb' && to == 'kg') return poundsToKilograms(value);
        return null;
    }
  }

  /// Returns an error message for physically impossible input, else null.
  static String? validate(UnitCategory category, String from, double value) {
    if (category != UnitCategory.temperature) {
      return value < 0 ? 'Value cannot be negative' : null;
    }
    final kelvin = convert(category: category, from: from, to: 'K', value: value)!;
    // The small tolerance absorbs floating-point rounding at absolute zero.
    return kelvin < -1e-9 ? 'Below absolute zero' : null;
  }

  /// Human-readable formula for a conversion pair.
  static String formulaFor({
    required UnitCategory category,
    required String from,
    required String to,
  }) {
    if (from == to) return 'Same unit — value is unchanged.';
    switch (category) {
      case UnitCategory.temperature:
        if (from == '°C' && to == '°F') return '°F = °C × 9/5 + 32';
        if (from == '°F' && to == '°C') return '°C = (°F − 32) × 5/9';
        if (from == '°C' && to == 'K') return 'K = °C + 273.15';
        if (from == 'K' && to == '°C') return '°C = K − 273.15';
        if (from == '°F' && to == 'K') return 'K = (°F − 32) × 5/9 + 273.15';
        if (from == 'K' && to == '°F') return '°F = (K − 273.15) × 9/5 + 32';
        return '';
      case UnitCategory.length:
        if (from == 'm' && to == 'ft') return 'ft = m ÷ 0.3048';
        if (from == 'ft' && to == 'm') return 'm = ft × 0.3048';
        if (from == 'm' && to == 'cm') return 'cm = m × 100';
        if (from == 'cm' && to == 'm') return 'm = cm ÷ 100';
        if (from == 'ft' && to == 'cm') return 'cm = ft × 30.48';
        if (from == 'cm' && to == 'ft') return 'ft = cm ÷ 30.48';
        return '';
      case UnitCategory.weight:
        if (from == 'kg' && to == 'lb') return 'lb = kg ÷ 0.45359237';
        if (from == 'lb' && to == 'kg') return 'kg = lb × 0.45359237';
        return '';
    }
  }
}

/// Like double.tryParse, but also rejects NaN and Infinity.
double? parseFinite(String text) {
  final value = double.tryParse(text.trim());
  return value != null && value.isFinite ? value : null;
}

/// Up to 4 decimals; very large or small numbers use scientific notation.
String formatNumber(double v) {
  if (v == 0) return '0';
  if (v.abs() >= 1e12 || v.abs() < 0.0001) return v.toStringAsExponential(4);
  // Remove trailing zeros (and the point, if nothing follows it).
  return v.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');
}
