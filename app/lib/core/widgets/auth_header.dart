import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      width: double.infinity,
      child: ClipPath(
        clipper: _WaveBottomClipper(),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.brownDark, AppColors.brownHeader],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -30,
                left: -20,
                child: _DecorCircle(size: 130, color: AppColors.cream.withValues(alpha: 0.08)),
              ),
              Positioned(
                top: 20,
                right: -35,
                child: _DecorCircle(size: 150, color: AppColors.cream.withValues(alpha: 0.07)),
              ),
              Positioned(
                right: 20,
                bottom: 26,
                child: CustomPaint(
                  size: const Size(84, 72),
                  painter: _BowlSilhouettePainter(),
                ),
              ),
              SafeArea(
                bottom: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.cream.withValues(alpha: 0.28), width: 1.5),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Kuliner Nusa',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LeafMotif extends StatelessWidget {
  final double size;

  const LeafMotif({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _LeafPainter(),
    );
  }
}

class _DecorCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _DecorCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _WaveBottomClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - 26);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height,
      size.width * 0.5,
      size.height - 16,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height - 32,
      size.width,
      size.height - 10,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _BowlSilhouettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.cream.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;

    final bowl = Path()
      ..moveTo(size.width * 0.1, size.height * 0.52)
      ..lineTo(size.width * 0.9, size.height * 0.52)
      ..quadraticBezierTo(size.width * 0.84, size.height * 0.92, size.width * 0.5, size.height * 0.92)
      ..quadraticBezierTo(size.width * 0.16, size.height * 0.92, size.width * 0.1, size.height * 0.52)
      ..close();
    canvas.drawPath(bowl, paint);

    final steamPaint = Paint()
      ..color = AppColors.cream.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    for (final xFactor in [0.34, 0.5, 0.66]) {
      final x = size.width * xFactor;
      final steam = Path()
        ..moveTo(x, size.height * 0.44)
        ..quadraticBezierTo(x - 5, size.height * 0.30, x + 2, size.height * 0.18);
      canvas.drawPath(steam, steamPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LeafPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final leafPaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.yellow, AppColors.orange],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final leaf = Path()
      ..moveTo(size.width * 0.15, size.height * 0.85)
      ..quadraticBezierTo(size.width * 0.1, size.height * 0.2, size.width * 0.88, size.height * 0.12)
      ..quadraticBezierTo(size.width * 0.8, size.height * 0.85, size.width * 0.15, size.height * 0.85)
      ..close();
    canvas.drawPath(leaf, leafPaint);

    final veinPaint = Paint()
      ..color = AppColors.brownDark.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawLine(
      Offset(size.width * 0.2, size.height * 0.8),
      Offset(size.width * 0.72, size.height * 0.28),
      veinPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
