import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Global [ValueNotifier] for the temperature unit (°C or °F).
/// All temperatures from the backend are in Celsius — use [format] to display.
class TemperatureUnitNotifier extends ValueNotifier<String> {
  TemperatureUnitNotifier._(super.value);

  static final TemperatureUnitNotifier instance =
      TemperatureUnitNotifier._('°C');

  static const _key = 'temperature_unit';

  bool get isFahrenheit => value == '°F';

  /// Call once at startup (after [WidgetsFlutterBinding.ensureInitialized]).
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    instance.value = prefs.getString(_key) ?? '°C';
  }

  void setUnit(String unit) {
    value = unit;
    SharedPreferences.getInstance().then((p) => p.setString(_key, unit));
  }

  /// Convert a Celsius value to the current display unit.
  double convert(double celsius) =>
      isFahrenheit ? celsius * 9 / 5 + 32 : celsius;

  /// Format a Celsius value as a display string, e.g. "38.5°C" or "101.3°F".
  String format(double celsius) =>
      '${convert(celsius).toStringAsFixed(1)}$value';
}
