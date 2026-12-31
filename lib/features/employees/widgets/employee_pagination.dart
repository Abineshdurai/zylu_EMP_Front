import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../models/employee_response.dart';

/// Server-side pagination control bar showing range, page size, and navigation.
class EmployeePagination extends StatelessWidget {
  const EmployeePagination({
    super.key,
    required this.pagination,
    required this.isLoading,
    required this.onPrevious,
    required this.onNext,
    required this.onPerPageChanged,
  });

  final PaginationMeta pagination;
  final bool isLoading;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<int> onPerPageChanged;

  @override
  Widget build(BuildContext context) {
    final total = pagination.total;
    final from = pagination.from ?? (total == 0 ? 0 : 1);
    final to = pagination.to ?? total;
    final safePerPage = AppConstants.pageSizeOptions.contains(pagination.perPage)
        ? pagination.perPage
        : AppConstants.defaultPerPage;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                total == 0 ? '0 records' : 'Showing $from–$to of $total',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                'Per page:',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(width: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: AppRadii.smAll,
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: safePerPage,
                    isDense: true,
                    borderRadius: AppRadii.mdAll,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.textPrimary,
                    ),
                    items: AppConstants.pageSizeOptions
                        .map(
                          (size) => DropdownMenuItem<int>(
                            value: size,
                            child: Text('$size'),
                          ),
                        )
                        .toList(),
                    onChanged: isLoading
                        ? null
                        : (value) {
                            if (value != null) onPerPageChanged(value);
                          },
                  ),
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PaginationIconButton(
                label: 'Prev',
                icon: Icons.chevron_left_rounded,
                onPressed: (!isLoading && pagination.hasPreviousPage)
                    ? onPrevious
                    : null,
                iconLeading: true,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Text(
                  'Page ${pagination.currentPage} of ${pagination.safeLastPage}',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _PaginationIconButton(
                label: 'Next',
                icon: Icons.chevron_right_rounded,
                onPressed:
                    (!isLoading && pagination.hasNextPage) ? onNext : null,
                iconLeading: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaginationIconButton extends StatelessWidget {
  const _PaginationIconButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.iconLeading,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool iconLeading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final fgColor = enabled ? AppColors.obsidian : AppColors.textMuted;

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: fgColor,
        side: BorderSide(
          color: enabled ? AppColors.borderStrong : AppColors.border,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: const Size(0, 36),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.smAll),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconLeading) Icon(icon, size: 18, color: fgColor),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: fgColor,
            ),
          ),
          if (!iconLeading) Icon(icon, size: 18, color: fgColor),
        ],
      ),
    );
  }
}
