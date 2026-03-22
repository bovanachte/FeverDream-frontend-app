import 'package:feverdream_frontend/api/temperature_api.dart';
import 'package:feverdream_frontend/models/sensor/measurement_type.dart';
import 'package:feverdream_frontend/models/sensor/temperature_request.dart';
import 'package:feverdream_frontend/theme/app_colors.dart';
import 'package:feverdream_frontend/theme/temperature_unit_notifier.dart';
import 'package:feverdream_frontend/widgets/common/app_scaffold.dart';
import 'package:feverdream_frontend/widgets/fever/event_type_card.dart';
import 'package:feverdream_frontend/widgets/common/rounded_field.dart';
import 'package:feverdream_frontend/widgets/common/time_picker_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AddManualTemperaturePage extends StatefulWidget {
  final int childId;

  const AddManualTemperaturePage({
    super.key,
    required this.childId,
  });

  @override
  State<AddManualTemperaturePage> createState() =>
      _AddManualTemperaturePageState();
}

class _AddManualTemperaturePageState extends State<AddManualTemperaturePage> {
  MeasurementType _selectedType = MeasurementType.forehead;

  final TextEditingController _tempController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  DateTime? _selectedTime;
  bool _saving = false;

  @override
  void dispose() {
    _tempController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final tempText = _tempController.text.trim();
    if (tempText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a temperature value.")),
      );
      return;
    }

    final value = double.tryParse(tempText.replaceAll(',', '.'));
    if (value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid temperature value.")),
      );
      return;
    }

    final unit = TemperatureUnitNotifier.instance;
    final minVal = unit.isFahrenheit ? 93.2 : 34.0;
    final maxVal = unit.isFahrenheit ? 108.5 : 42.5;
    if (value < minVal || value > maxVal) {
      final c = AppColors.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Temperature must be between ${minVal.toStringAsFixed(1)} and ${maxVal.toStringAsFixed(1)} ${unit.value}.",
          ),
          backgroundColor: c.errorRed,
        ),
      );
      return;
    }

    // Convert to °C, then apply measurement-site offset to get
    // rectal-equivalent core temperature before sending to the backend.
    final celsiusValue = (unit.isFahrenheit ? (value - 32) * 5 / 9 : value)
        + _selectedType.coreOffsetCelsius;

    if (_saving) return;
    setState(() => _saving = true);

    try {
      final request = TemperatureRequest(
        childId: widget.childId,
        value: celsiusValue,
        measurementType: _selectedType,
        recordedAt: _selectedTime ?? DateTime.now(),
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );
      await TemperatureApi().addReading(request);

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      final c = AppColors.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error saving: $e"),
          backgroundColor: c.errorRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return AppScaffoldWithNav(
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Header
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, color: c.textPrimary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),
                Text(
                  "Record temperature",
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Measurement type
            Text(
              "Measurement type",
              style: TextStyle(color: c.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildTypeCard(MeasurementType.forehead, c),
                const SizedBox(width: 8),
                _buildTypeCard(MeasurementType.rectal, c),
                const SizedBox(width: 8),
                _buildTypeCard(MeasurementType.oral, c),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildTypeCard(MeasurementType.armpit, c),
                const SizedBox(width: 8),
                _buildTypeCard(MeasurementType.ear, c),
              ],
            ),
            const SizedBox(height: 20),

            // Temperature value
            ValueListenableBuilder<String>(
              valueListenable: TemperatureUnitNotifier.instance,
              builder: (_, unit, _) => Text(
                "Temperature ($unit)",
                style: TextStyle(color: c.textSecondary, fontSize: 12),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _tempController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              style: TextStyle(color: c.textPrimary),
              decoration: InputDecoration(
                filled: true,
                fillColor: c.cardBackground,
                hintText: TemperatureUnitNotifier.instance.isFahrenheit
                    ? "e.g. 101.3"
                    : "e.g. 38.5",
                hintStyle: TextStyle(color: c.textTertiary),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: c.accentPink, width: 1),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Time picker
            Text(
              "Time",
              style: TextStyle(color: c.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 6),
            TimePickerField(
              value: _selectedTime,
              onChanged: (t) => setState(() => _selectedTime = t),
            ),
            const SizedBox(height: 16),

            // Note
            Text(
              "Optional note",
              style: TextStyle(color: c.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 6),
            RoundedField(
              controller: _noteController,
              minLines: 3,
              maxLines: 5,
            ),
            const SizedBox(height: 8),
            Text(
              "This information helps your doctor see patterns.",
              style: TextStyle(color: c.textTertiary, fontSize: 11),
            ),
            const SizedBox(height: 24),

            // Save button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.buttonPink,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _saving ? null : _save,
                child: Text(
                  _saving ? "Saving..." : "Save temperature",
                  style: TextStyle(
                    color: c.onAccent,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeCard(MeasurementType type, AppColors c) {
    return EventTypeCard(
      label: type.label,
      icon: type.icon,
      selected: _selectedType == type,
      onTap: () => setState(() => _selectedType = type),
    );
  }
}
