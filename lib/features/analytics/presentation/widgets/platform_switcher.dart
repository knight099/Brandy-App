import 'package:flutter/material.dart';
import '../../../../core/theme/oddcreator_theme.dart';

class PlatformSwitcher extends StatelessWidget {
  final String? selectedPlatform;
  final ValueChanged<String?> onChanged;

  const PlatformSwitcher({
    super.key,
    required this.selectedPlatform,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildChip(null, 'All', Icons.dashboard_outlined),
        const SizedBox(width: 8),
        _buildChip('instagram', 'Instagram', Icons.camera_alt_outlined),
        const SizedBox(width: 8),
        _buildChip('youtube', 'YouTube', Icons.play_circle_outline),
      ],
    );
  }

  Widget _buildChip(String? platform, String label, IconData icon) {
    final isActive = selectedPlatform == platform;
    return GestureDetector(
      onTap: () => onChanged(platform),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? OddCreatorColors.navBar : OddCreatorColors.offWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? OddCreatorColors.navBar : OddCreatorColors.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isActive ? Colors.white : OddCreatorColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: OddCreatorTypography.bodySmall.copyWith(
                color: isActive ? Colors.white : OddCreatorColors.textSecondary,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
