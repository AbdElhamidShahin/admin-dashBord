import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';

// ─── Page Header ────────────────────────────────────────────────────────────

class PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? action;

  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w700,
                )),
            SizedBox(height: 4.h),
            Text(subtitle,
                style:
                    TextStyle(color: AppTheme.textSecondary, fontSize: 13.sp)),
          ],
        ),
        const Spacer(),
        if (action != null) action!,
      ],
    );
  }
}

// ─── Stat Card ───────────────────────────────────────────────────────────────

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: color, size: 18.sp),
              ),
              const Spacer(),
              Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Active',
                  style: TextStyle(
                      color: AppTheme.accent,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            value,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 24.sp,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          SizedBox(height: 3.h),
          Text(
            label,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.sp),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          if (subtitle != null) ...[
            SizedBox(height: 2.h),
            Text(
              subtitle!,
              style: TextStyle(color: AppTheme.textMuted, fontSize: 10.sp),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ],
        ],
      ),
    );
  }
}

// ─── App Button ───────────────────────────────────────────────────────────────

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isOutlined;
  final bool isDanger;
  final double? width;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isOutlined = false,
    this.isDanger = false,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isDanger
        ? AppTheme.error
        : isOutlined
            ? Colors.transparent
            : AppTheme.primary;
    final fgColor = isOutlined ? AppTheme.textPrimary : Colors.white;
    final border = isOutlined
        ? BorderSide(color: isDanger ? AppTheme.error : AppTheme.cardBorder)
        : BorderSide.none;

    Widget child = isLoading
        ? SizedBox(
            width: 16.w,
            height: 16.w,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: fgColor))
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16.sp, color: fgColor),
                SizedBox(width: 8.w),
              ],
              Text(label,
                  style: TextStyle(
                      color: fgColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.sp)),
            ],
          );

    return SizedBox(
      width: width,
      height: 38.h,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          elevation: 0,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: border,
          ),
        ),
        child: child,
      ),
    );
  }
}

// ─── Empty State ────────────────────────────────────────────────────────────

class EmptyState extends StatelessWidget {
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.message,
    required this.icon,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64.w,
            height: 64.w,
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.cardBorder),
            ),
            child: Icon(icon, color: AppTheme.textMuted, size: 28.sp),
          ),
          SizedBox(height: 16.h),
          Text(message,
              style:
                  TextStyle(color: AppTheme.textSecondary, fontSize: 14.sp)),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: 16.h),
            AppButton(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}

// ─── Confirm Delete Dialog ───────────────────────────────────────────────────

Future<bool?> showDeleteConfirmDialog(BuildContext context, String name) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppTheme.card,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppTheme.cardBorder)),
      title: Text('Delete "$name"?',
          style: const TextStyle(color: AppTheme.textPrimary)),
      content: Text(
        'هذا الإجراء لا يمكن التراجع عنه. سيتم حذف العنصر.',
        style: TextStyle(color: AppTheme.textSecondary, fontSize: 13.sp),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('إلغاء',
              style: TextStyle(color: AppTheme.textSecondary)),
        ),
        AppButton(
          label: 'Delete',
          isDanger: true,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
        SizedBox(width: 4.w),
      ],
    ),
  );
}

// ─── Loading Overlay ────────────────────────────────────────────────────────

class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black38,
      child: const Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      ),
    );
  }
}

// ─── Image Preview Widget ────────────────────────────────────────────────────

class NetworkImagePreview extends StatelessWidget {
  final String? url;
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const NetworkImagePreview({
    super.key,
    this.url,
    this.width = 48,
    this.height = 48,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final br = borderRadius ?? BorderRadius.circular(8);
    if (url == null || url!.isEmpty) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: br,
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Icon(Icons.image_outlined,
            color: AppTheme.textMuted, size: 20.sp),
      );
    }
    return ClipRRect(
      borderRadius: br,
      child: Image.network(
        url!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: width,
          height: height,
          color: AppTheme.surface,
          child: Icon(Icons.broken_image_outlined,
              color: AppTheme.textMuted, size: 20.sp),
        ),
      ),
    );
  }
}

// ─── Section Container ───────────────────────────────────────────────────────

class SectionContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;

  const SectionContainer({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: child,
    );
  }
}

// ─── Status Badge ────────────────────────────────────────────────────────────

class StatusBadge extends StatelessWidget {
  final bool isActive;
  final String? activeLabel;
  final String? inactiveLabel;

  const StatusBadge({
    super.key,
    required this.isActive,
    this.activeLabel,
    this.inactiveLabel,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppTheme.accent : AppTheme.textMuted;
    final label = isActive
        ? (activeLabel ?? 'Active')
        : (inactiveLabel ?? 'Inactive');

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.w,
            height: 6.w,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: 6.w),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
