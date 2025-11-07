import 'package:flutter/material.dart';

class AnimatedGradientButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isActive;
  final double width;
  final double height;
  final double borderRadius;
  final List<Color> gradientColors;
  final List<Color> hoverGradientColors;
  final List<Color> activeGradientColors;
  final TextStyle textStyle;
  final Duration animationDuration;

  const AnimatedGradientButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.isActive = false,
    this.width = double.infinity,
    this.height = 50,
    this.borderRadius = 8.0,
    this.gradientColors = const [Color(0xFF2196F3), Color(0xFF0D47A1)],
    this.hoverGradientColors = const [Color(0xFF42A5F5), Color(0xFF1976D2)],
    this.activeGradientColors = const [Color(0xFF1E88E5), Color(0xFF0D47A1)],
    this.textStyle = const TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    this.animationDuration = const Duration(milliseconds: 200),
  }) : super(key: key);

  @override
  State<AnimatedGradientButton> createState() => _AnimatedGradientButtonState();
}

class _AnimatedGradientButtonState extends State<AnimatedGradientButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onPressed();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: widget.animationDuration,
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.isActive
                  ? widget.activeGradientColors
                  : _isHovered
                  ? widget.hoverGradientColors
                  : widget.gradientColors,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                spreadRadius: 1,
                blurRadius: 5,
                offset: Offset(0, _isHovered ? 4 : 2),
              ),
            ],
          ),
          transform: Matrix4.identity()
            ..translate(
              0.0,
              _isHovered ? -2.0 : 0.0,
              0.0,
            ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onPressed,
              splashColor: Colors.white24,
              borderRadius: BorderRadius.circular(widget.borderRadius),
              child: Container(
                alignment: Alignment.center,
                child: Text(
                  widget.text,
                  style: widget.textStyle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}