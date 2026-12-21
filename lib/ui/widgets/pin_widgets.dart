import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/app_i18n.dart';
import '../../theme/app_theme.dart';

/// 图钉统一向右倾斜 30°。
const double _pinTilt = math.pi / 6;

/// 卡片右上角的图钉按钮：置顶后填充主色图标，未置顶只显示描边图标。
class PinButton extends StatelessWidget {
  const PinButton({super.key, required this.pinned, required this.onPressed});

  final bool pinned;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = pinned ? AppColors.primary : AppColors.textSecondary;
    return Tooltip(
      message: pinned ? t.unpin : t.pin,
      child: Material(
        type: MaterialType.transparency,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 26,
            height: 26,
            child: Transform.rotate(
              angle: _pinTilt,
              child: Icon(
                pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                size: 14,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 置顶分区标题：图钉图标 + 分区名 + 「已置顶 N / L」+ 虚线分割。
class PinnedSectionHeader extends StatelessWidget {
  const PinnedSectionHeader({
    super.key,
    required this.title,
    required this.count,
    required this.limit,
  });

  final String title;
  final int count;
  final int limit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Row(
        children: [
          Transform.rotate(
            angle: _pinTilt,
            child: Icon(
              Icons.push_pin_rounded,
              size: 13,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              letterSpacing: 1,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            t.pinnedCount(count, limit),
            style: TextStyle(
              color: AppColors.textSecondary.withValues(alpha: 0.65),
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: DashedLine(
              color: AppColors.textSecondary.withValues(alpha: 0.28),
            ),
          ),
        ],
      ),
    );
  }
}

/// 一条水平虚线（1px，4px 实 / 4px 空）。
class DashedLine extends StatelessWidget {
  const DashedLine({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      child: CustomPaint(
        painter: _DashedLinePainter(color),
        size: Size.infinite,
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dash = 4.0;
    const gap = 4.0;
    for (double x = 0; x < size.width; x += dash + gap) {
      final end = (x + dash).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, 0.5), Offset(end, 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// 置顶 / 取消置顶后若达到上限，弹出 2 秒提示。
Future<void> togglePinWithFeedback(
  BuildContext context, {
  required Future<bool> Function() toggle,
  required int limit,
}) async {
  final ok = await toggle();
  if (ok || !context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(t.pinLimitReached(limit)),
        duration: const Duration(seconds: 2),
      ),
    );
}
