import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/shared/widgets/ec_empty_state.dart';

/// Reusable placeholder screen for module routes before feature implementation.
class PlaceholderFeatureScreen extends StatelessWidget {
  const PlaceholderFeatureScreen({
    required this.featureName,
    required this.loopReference,
    this.icon = Icons.construction_rounded,
    super.key,
  });

  final String featureName;
  final String loopReference;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(featureName),
      ),
      body: ECEmptyState(
        title: featureName,
        message: 'This module is scheduled for implementation in $loopReference.',
        icon: icon,
      ),
    );
  }
}
