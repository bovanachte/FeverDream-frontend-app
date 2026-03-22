import 'package:flutter/material.dart';

enum MeasurementType { forehead, rectal, oral, armpit, ear }

extension MeasurementTypeExt on MeasurementType {
  String get label {
    switch (this) {
      case MeasurementType.forehead: return 'Forehead';
      case MeasurementType.rectal:   return 'Rectal';
      case MeasurementType.oral:     return 'Oral';
      case MeasurementType.armpit:   return 'Armpit';
      case MeasurementType.ear:      return 'Ear';
    }
  }

  String get apiValue {
    switch (this) {
      case MeasurementType.forehead: return 'forehead';
      case MeasurementType.rectal:   return 'rectal';
      case MeasurementType.oral:     return 'oral';
      case MeasurementType.armpit:   return 'armpit';
      case MeasurementType.ear:      return 'ear';
    }
  }

  IconData get icon {
    switch (this) {
      case MeasurementType.forehead: return Icons.face_outlined;
      case MeasurementType.rectal:   return Icons.thermostat;
      case MeasurementType.oral:     return Icons.local_hospital_outlined;
      case MeasurementType.armpit:   return Icons.accessibility_new_outlined;
      case MeasurementType.ear:      return Icons.hearing_outlined;
    }
  }

  /// Offset in °C added to convert this measurement to a rectal-equivalent
  /// (core body) temperature before storing to the backend.
  /// Values are clinical midpoint estimates; rectal is the reference standard.
  double get coreOffsetCelsius {
    switch (this) {
      case MeasurementType.rectal:   return 0.0;
      case MeasurementType.ear:      return 0.4;
      case MeasurementType.oral:     return 0.4;
      case MeasurementType.forehead: return 0.5;
      case MeasurementType.armpit:   return 0.7;
    }
  }
}
