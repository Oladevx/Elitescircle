import 'package:flutter/material.dart';

/// Filterable or selectable chip primitive matching ElitesCircle design system.
class ECChip extends StatelessWidget {
  const ECChip({
    required this.label,
    this.isSelected = false,
    this.onSelected,
    this.avatar,
    this.onDeleted,
    super.key,
  });

  final String label;
  final bool isSelected;
  final ValueChanged<bool>? onSelected;
  final Widget? avatar;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: onSelected,
      avatar: avatar,
      onDeleted: onDeleted,
      showCheckmark: false,
    );
  }
}
