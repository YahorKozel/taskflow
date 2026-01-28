import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';

class Btn extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool loading;
  final bool outline;
  final bool secondary;
  final IconData? icon;
  final Color? color;

  const Btn({
    super.key,
    required this.text,
    this.onTap,
    this.loading = false,
    this.outline = false,
    this.secondary = false,
    this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext ctx) {
    final bg = color ?? (secondary ? C.bgCardHover : C.accent);

    if (outline) {
      return OutlinedButton(
        onPressed: loading ? null : onTap,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: bg),
          foregroundColor: bg,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: _child(ctx),
      );
    }

    return ElevatedButton(
      onPressed: loading ? null : onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 0,
      ),
      child: _child(ctx),
    );
  }

  Widget _child(BuildContext ctx) {
    if (loading) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      );
    }

    final textWidget = Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 14,
        color: outline ? null : Colors.white,
      ),
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    );

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Flexible(child: textWidget),
        ],
      );
    }

    return textWidget;
  }
}

class BtnIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final Color? color;
  final double size;

  const BtnIcon({
    super.key,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.color,
    this.size = 24,
  });

  @override
  Widget build(BuildContext ctx) {
    return IconButton(
      icon: Icon(icon, color: color ?? C.textSecondary, size: size),
      onPressed: onTap,
      tooltip: tooltip,
    );
  }
}

class BtnText extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final Color? color;

  const BtnText({
    super.key,
    required this.text,
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext ctx) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(foregroundColor: color ?? C.accent),
      child: Text(text),
    );
  }
}

class BtnFloat extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;
  final String? tooltip;

  const BtnFloat({
    super.key,
    required this.icon,
    this.onTap,
    this.color,
    this.tooltip,
  });

  @override
  Widget build(BuildContext ctx) {
    final bg = color ?? C.orange;
    return FloatingActionButton(
      onPressed: onTap,
      tooltip: tooltip,
      backgroundColor: bg,
      foregroundColor: Colors.black,
      elevation: 4,
      child: Icon(icon),
    );
  }
}
