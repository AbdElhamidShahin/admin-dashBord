import 'package:flutter/material.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';

// ═══════════════════════════════════════════════════════════════════════════════
//  STAYLY SHARED WIDGETS
// ═══════════════════════════════════════════════════════════════════════════════

// ─── Page Header ──────────────────────────────────────────────────────────────
/// Stayly-style page header: eyebrow + serif title + description + action button

class PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? eyebrow;
  final Widget? action;

  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.eyebrow,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 640;
    // Use plain responsive values — .sp with 1440 designSize crushes fonts on mobile
    final titleFontSize = isMobile ? 24.0 : 34.0;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Text(
            eyebrow!.toUpperCase(),
            style: const TextStyle(
              color: AppTheme.primary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
        ],
        Text(
          title,
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: titleFontSize,
            fontWeight: FontWeight.w400,
            fontFamily: 'Merriweather',
            height: 1.15,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppTheme.textMuted,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          content,
          if (action != null) ...[
            const SizedBox(height: 16),
            action!,
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: content),
        if (action != null) action!,
      ],
    );
  }
}

// ─── Primary Gradient Button ──────────────────────────────────────────────────
/// Stayly primary CTA — deep teal gradient with glow shadow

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
    if (isOutlined) {
      return SizedBox(
        width: width,
        height: 36,
        child: OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: isDanger ? AppTheme.error : AppTheme.textPrimary,
            side: BorderSide(
              color: isDanger ? AppTheme.error : AppTheme.border,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            ),
          ),
          child: _child(isDanger ? AppTheme.error : AppTheme.textPrimary),
        ),
      );
    }

    final bg = isDanger ? AppTheme.error : AppTheme.primary;

    return SizedBox(
      width: width,
      height: 40,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isDanger ? null : AppTheme.primaryGradient,
          color: isDanger ? AppTheme.error : null,
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          boxShadow: isDanger ? null : AppTheme.shadowGlow,
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: AppTheme.textOnPrimary,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
            ),
          ),
          child: _child(AppTheme.textOnPrimary),
        ),
      ),
    );
  }

  Widget _child(Color fg) {
    if (isLoading) {
      return SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2, color: fg),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 8),
        ],
        Text(label,
            style: TextStyle(
                color: fg, fontWeight: FontWeight.w500, fontSize: 14)),
      ],
    );
  }
}

// ─── Stat Card ────────────────────────────────────────────────────────────────
/// Stayly metric card — white gradient card, serif value, icon tile

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;
  final String? changeText;
  final bool? changePositive;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
    this.changeText,
    this.changePositive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space20),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.shadowXs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 34,
              fontWeight: FontWeight.w400,
              fontFamily: 'Merriweather',
              height: 1.1,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (changeText != null && changePositive != null) ...[
                _ChangePill(text: changeText!, positive: changePositive!),
                const SizedBox(width: 8),
              ],
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChangePill extends StatelessWidget {
  final String text;
  final bool positive;
  const _ChangePill({required this.text, required this.positive});

  @override
  Widget build(BuildContext context) {
    final color = positive ? AppTheme.success : AppTheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            positive ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 2),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Status Badge ──────────────────────────────────────────────────────────────
/// Pill badge with dot indicator — Stayly status system

class StatusBadge extends StatelessWidget {
  final String label;
  final _BadgeVariant variant;

  const StatusBadge.success({super.key, required this.label})
      : variant = _BadgeVariant.success;
  const StatusBadge.warning({super.key, required this.label})
      : variant = _BadgeVariant.warning;
  const StatusBadge.error({super.key, required this.label})
      : variant = _BadgeVariant.error;
  const StatusBadge.primary({super.key, required this.label})
      : variant = _BadgeVariant.primary;
  const StatusBadge.muted({super.key, required this.label})
      : variant = _BadgeVariant.muted;

  const StatusBadge({
    super.key,
    required this.label,
    this.variant = _BadgeVariant.muted,
  });

  // Convenience: pick variant from booking status string
  factory StatusBadge.fromStatus(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'active':
      case 'live':
      case 'available':
        return StatusBadge.success(label: _arabicStatus(status));
      case 'pending':
      case 'maintenance':
      case 'cleaning':
        return StatusBadge.warning(label: _arabicStatus(status));
      case 'cancelled':
      case 'failed':
        return StatusBadge.error(label: _arabicStatus(status));
      case 'booked':
      case 'paid':
      case 'partially paid':
        return StatusBadge.primary(label: _arabicStatus(status));
      default:
        return StatusBadge.muted(label: _arabicStatus(status));
    }
  }

  static String _arabicStatus(String s) {
    const map = {
      'confirmed':     'مؤكد',
      'active':        'نشط',
      'live':          'مفعّل',
      'available':     'متاحة',
      'pending':       'معلق',
      'maintenance':   'صيانة',
      'cleaning':      'تنظيف',
      'cancelled':     'ملغي',
      'failed':        'فاشل',
      'booked':        'محجوز',
      'paid':          'مدفوع',
      'draft':         'مسودة',
      'paused':        'موقوف',
      'partially paid': 'مدفوع جزئياً',
    };
    return map[s.toLowerCase()] ?? s;
  }

  @override
  Widget build(BuildContext context) {
    Color fg, bg, ring;
    switch (variant) {
      case _BadgeVariant.success:
        fg = AppTheme.success;
        bg = const Color(0x1A2C9664);
        ring = const Color(0x332C9664);
        break;
      case _BadgeVariant.warning:
        fg = AppTheme.warning;
        bg = const Color(0x1FF59F0A);
        ring = const Color(0x40F59F0A);
        break;
      case _BadgeVariant.error:
        fg = AppTheme.error;
        bg = const Color(0x1ADF3A3A);
        ring = const Color(0x33DF3A3A);
        break;
      case _BadgeVariant.primary:
        fg = AppTheme.primary;
        bg = const Color(0x1A14545D);
        ring = const Color(0x3314545D);
        break;
      case _BadgeVariant.muted:
        fg = AppTheme.textMuted;
        bg = AppTheme.surface;
        ring = AppTheme.border;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        border: Border.all(color: ring, width: 1),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            )),
      ]),
    );
  }
}

enum _BadgeVariant { success, warning, error, primary, muted }

// ─── Section Container ────────────────────────────────────────────────────────
/// White card container with border + radius

class SectionContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;

  const SectionContainer({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(AppTheme.space20),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.shadowXs,
      ),
      child: child,
    );
  }
}

// ─── Table Card ───────────────────────────────────────────────────────────────
/// Stayly-style table wrapper with title, description, toolbar

class TableCard extends StatelessWidget {
  final String title;
  final String? description;
  final Widget? toolbar;
  final Widget child;

  const TableCard({
    super.key,
    required this.title,
    this.description,
    this.toolbar,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 640;
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.shadowXs,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.space20, vertical: AppTheme.space16),
          child: isMobile
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _TitleBlock(title: title, description: description),
                  if (toolbar != null) ...[
                    const SizedBox(height: 12),
                    toolbar!,
                  ],
                ])
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _TitleBlock(title: title, description: description),
                    if (toolbar != null) ...[
                      const Spacer(),
                      toolbar!,
                    ],
                  ],
                ),
        ),
        const Divider(height: 1, color: AppTheme.border),
        child,
      ]),
    );
  }
}

class _TitleBlock extends StatelessWidget {
  final String title;
  final String? description;
  const _TitleBlock({required this.title, this.description});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          )),
      if (description != null)
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(description!,
              style: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 12,
              )),
        ),
    ]);
  }
}

// ─── Entity Cell ──────────────────────────────────────────────────────────────
/// Icon tile + primary label + secondary label (hotel, city, room rows)

class EntityCell extends StatelessWidget {
  final Widget iconTile;
  final String primary;
  final String? secondary;

  const EntityCell({
    super.key,
    required this.iconTile,
    required this.primary,
    this.secondary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      iconTile,
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(primary,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            )),
        if (secondary != null)
          Text(secondary!,
              style: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 12,
              )),
      ]),
    ]);
  }
}

// ─── Icon Tile ─────────────────────────────────────────────────────────────────
/// Stayly icon tile — gradient or solid fill

class IconTile extends StatelessWidget {
  final IconData icon;
  final bool useGradient;
  final Color? bgColor;
  final Color? iconColor;
  final double size;

  const IconTile({
    super.key,
    required this.icon,
    this.useGradient = false,
    this.bgColor,
    this.iconColor,
    this.size = 40,
  });

  const IconTile.primary({super.key, required this.icon, this.size = 40})
      : useGradient = false,
        bgColor = const Color(0x1A14545D),
        iconColor = AppTheme.primary;

  const IconTile.gradient({super.key, required this.icon, this.size = 40})
      : useGradient = true,
        bgColor = null,
        iconColor = AppTheme.textOnPrimary;

  const IconTile.muted({super.key, required this.icon, this.size = 40})
      : useGradient = false,
        bgColor = AppTheme.backgroundAlt,
        iconColor = AppTheme.primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: useGradient ? AppTheme.primaryGradient : null,
        color: useGradient ? null : (bgColor ?? const Color(0x1A14545D)),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Icon(icon,
          size: size * 0.42,
          color: iconColor ?? AppTheme.primary),
    );
  }
}

// ─── Empty State ───────────────────────────────────────────────────────────────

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
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppTheme.backgroundAlt,
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                border: Border.all(color: AppTheme.border),
              ),
              child: Icon(icon, color: AppTheme.textMuted, size: 28),
            ),
            const SizedBox(height: 16),
            Text(message,
                style: const TextStyle(
                    color: AppTheme.textMuted, fontSize: 14),
                textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              AppButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Loading Overlay ───────────────────────────────────────────────────────────

class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white.withOpacity(0.6),
      child: const Center(
        child: CircularProgressIndicator(
          color: AppTheme.primary,
          strokeWidth: 2.5,
        ),
      ),
    );
  }
}

// ─── Network Image Preview ─────────────────────────────────────────────────────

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
    final br =
        borderRadius ?? BorderRadius.circular(AppTheme.radiusMedium);
    if (url == null || url!.isEmpty) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppTheme.backgroundAlt,
          borderRadius: br,
          border: Border.all(color: AppTheme.border),
        ),
        child: Icon(Icons.image_outlined,
            color: AppTheme.textMuted, size: width * 0.4),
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
          color: AppTheme.backgroundAlt,
          child: Icon(Icons.broken_image_outlined,
              color: AppTheme.textMuted, size: width * 0.4),
        ),
      ),
    );
  }
}

// ─── Confirm Delete Dialog ─────────────────────────────────────────────────────

Future<bool?> showDeleteConfirmDialog(BuildContext context, String name) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppTheme.card,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          side: const BorderSide(color: AppTheme.border)),
      title: Text('حذف "$name"؟',
          style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600)),
      content: const Text(
        'هذا الإجراء لا يمكن التراجع عنه.',
        style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.error,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
            ),
          ),
          child: const Text('حذف'),
        ),
        const SizedBox(width: 4), 
      ],
    ),
  );
}
