import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/ticket_model.dart';

/// Horizontal row of "All / Pending / In Progress / Resolved" filter chips.
/// Reused by both the user's and admin's ticket list screens.
class StatusFilterChips extends StatelessWidget {
  final TicketStatus? selected;
  final ValueChanged<TicketStatus?> onChanged;

  const StatusFilterChips({super.key, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        children: [
          _chip(context, label: 'All', value: null),
          const SizedBox(width: AppSpacing.sm),
          for (final status in TicketStatus.values) ...[
            _chip(context, label: status.label, value: status),
            const SizedBox(width: AppSpacing.sm),
          ],
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, {required String label, required TicketStatus? value}) {
    final isSelected = selected == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onChanged(value),
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      backgroundColor: AppColors.surface,
      side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
    );
  }
}
