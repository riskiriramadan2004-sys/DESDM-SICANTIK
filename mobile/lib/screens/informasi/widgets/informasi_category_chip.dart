import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class InformasiCategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const InformasiCategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        backgroundColor: AppColors.white,
        selectedColor: AppColors.navy,
        side: BorderSide(
          color: isSelected ? AppColors.navy : AppColors.line,
        ),
        labelStyle: TextStyle(
          color: isSelected ? AppColors.white : AppColors.charcoal,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        showCheckmark: false,
      ),
    );
  }
}