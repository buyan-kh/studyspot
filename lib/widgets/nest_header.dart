import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class NestHeader extends StatelessWidget {
  const NestHeader({super.key, this.trailing});

  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 12, 8),
        child: Row(
          children: [
            const HouseMark(size: 34),
            const SizedBox(width: 8),
            const Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Wordmark(size: 23),
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'Study',
            style: nunito(size: size, weight: FontWeight.w800, height: 1),
          ),
          TextSpan(
            text: 'Nest',
            style: nunito(
              size: size,
              weight: FontWeight.w800,
              height: 1,
              color: AppColors.coral,
            ),
          ),
        ],
      ),
    );
  }
}

class HouseMark extends StatelessWidget {
  const HouseMark({super.key, this.size = 42});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: const _HousePainter());
  }
}

class _HousePainter extends CustomPainter {
  const _HousePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, s, s),
        Radius.circular(s * 0.28),
      ),
      Paint()..color = const Color(0xFFFFE8DC),
    );

    final roof =
        Path()
          ..moveTo(s * 0.16, s * 0.46)
          ..lineTo(s * 0.50, s * 0.16)
          ..lineTo(s * 0.84, s * 0.46)
          ..close();
    canvas.drawPath(roof, Paint()..color = AppColors.coral);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.24, s * 0.42, s * 0.52, s * 0.40),
        Radius.circular(s * 0.08),
      ),
      Paint()..color = const Color(0xFFFFF8F3),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.42, s * 0.56, s * 0.16, s * 0.26),
        Radius.circular(s * 0.08),
      ),
      Paint()..color = AppColors.coral,
    );

    final paw = Paint()..color = AppColors.navy;
    canvas.drawCircle(Offset(s * 0.50, s * 0.36), s * 0.035, paw);
    canvas.drawCircle(Offset(s * 0.44, s * 0.30), s * 0.018, paw);
    canvas.drawCircle(Offset(s * 0.50, s * 0.28), s * 0.018, paw);
    canvas.drawCircle(Offset(s * 0.56, s * 0.30), s * 0.018, paw);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
