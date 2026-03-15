import 'package:feverdream_frontend/models/child/child.dart';

/// A child enriched with their latest monitoring data, assembled from
/// multiple API calls on the home (fever monitor) page.
class ChildSummary {
  final Child child;
  final double? latestTemp;
  final double? previousTemp;
  final String lastUpdated;
  final int? primarySensorId;

  const ChildSummary({
    required this.child,
    this.latestTemp,
    this.previousTemp,
    required this.lastUpdated,
    this.primarySensorId,
  });
}
