import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';

class DottedBg extends StatelessWidget {
  final Widget child;

  const DottedBg({super.key, required this.child});

  @override
  Widget build(BuildContext ctx) {
    return CustomPaint(
      painter: _DotPainter(),
      child: child,
    );
  }
}

class _DotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = C.border.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    const spacing = 20.0;
    const radius = 1.0;

    for (var x = 0.0; x < size.width; x += spacing) {
      for (var y = 0.0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class AppScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? fab;
  final Widget? bottomNav;
  final bool dots;

  const AppScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.fab,
    this.bottomNav,
    this.dots = true,
  });

  @override
  Widget build(BuildContext ctx) {
    final isDark = Theme.of(ctx).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: appBar,
      body: isDark && dots ? DottedBg(child: body) : body,
      floatingActionButton: fab,
      bottomNavigationBar: bottomNav,
    );
  }
}
