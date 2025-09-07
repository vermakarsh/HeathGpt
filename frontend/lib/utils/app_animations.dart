import 'package:flutter/material.dart';

class AppAnimations {
  // Page transition animations
  static Route<T> createSlideRoute<T>(Widget page, {SlideDirection direction = SlideDirection.right}) {
    Offset begin;
    switch (direction) {
      case SlideDirection.right:
        begin = const Offset(1.0, 0.0);
        break;
      case SlideDirection.left:
        begin = const Offset(-1.0, 0.0);
        break;
      case SlideDirection.up:
        begin = const Offset(0.0, 1.0);
        break;
      case SlideDirection.down:
        begin = const Offset(0.0, -1.0);
        break;
    }
    
    const end = Offset.zero;
    const curve = Curves.easeInOutQuart;

    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 350),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);

        return SlideTransition(
          position: offsetAnimation,
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
    );
  }

  // Fade transition
  static Route<T> createFadeRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 400),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          ),
          child: child,
        );
      },
    );
  }

  // Scale transition (for dialogs/popups)
  static Route<T> createScaleRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve: Curves.elasticOut,
          ),
          child: child,
        );
      },
    );
  }

  // Animated container for smooth UI changes
  static Widget animatedContainer({
    required Widget child,
    Duration duration = const Duration(milliseconds: 200),
    Color? color,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    BorderRadiusGeometry? borderRadius,
    double? width,
    double? height,
  }) {
    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeInOut,
      color: color,
      padding: padding,
      margin: margin,
      decoration: borderRadius != null
          ? BoxDecoration(
              color: color,
              borderRadius: borderRadius,
            )
          : null,
      width: width,
      height: height,
      child: child,
    );
  }

  // Animated button press effect
  static Widget animatedButton({
    required Widget child,
    required VoidCallback onPressed,
    Duration duration = const Duration(milliseconds: 150),
  }) {
    return _AnimatedButtonWidget(
      onPressed: onPressed,
      duration: duration,
      child: child,
    );
  }

  // Stagger animation for lists
  static Widget staggeredList({
    required List<Widget> children,
    Duration interval = const Duration(milliseconds: 100),
    ScrollController? scrollController,
  }) {
    return ListView.builder(
      controller: scrollController,
      itemCount: children.length,
      itemBuilder: (context, index) {
        return AnimatedContainer(
          duration: Duration(milliseconds: 300 + (index * interval.inMilliseconds)),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, 0, 0),
          child: children[index],
        );
      },
    );
  }
}

enum SlideDirection { left, right, up, down }

class _AnimatedButtonWidget extends StatefulWidget {
  final Widget child;
  final VoidCallback onPressed;
  final Duration duration;

  const _AnimatedButtonWidget({
    required this.child,
    required this.onPressed,
    required this.duration,
  });

  @override
  State<_AnimatedButtonWidget> createState() => _AnimatedButtonWidgetState();
}

class _AnimatedButtonWidgetState extends State<_AnimatedButtonWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
    widget.onPressed();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: widget.child,
          );
        },
      ),
    );
  }
}

// Responsive utilities
class ResponsiveHelper {
  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  static bool isSmallScreen(BuildContext context) {
    return getScreenWidth(context) < 600;
  }

  static bool isMediumScreen(BuildContext context) {
    final width = getScreenWidth(context);
    return width >= 600 && width < 1200;
  }

  static bool isLargeScreen(BuildContext context) {
    return getScreenWidth(context) >= 1200;
  }

  static double responsiveFontSize(BuildContext context, double baseSize) {
    final width = getScreenWidth(context);
    if (width < 360) return baseSize * 0.9;
    if (width < 400) return baseSize * 0.95;
    if (width > 600) return baseSize * 1.1;
    return baseSize;
  }

  static EdgeInsets responsivePadding(BuildContext context) {
    final width = getScreenWidth(context);
    if (width < 360) return const EdgeInsets.all(12.0);
    if (width < 400) return const EdgeInsets.all(16.0);
    if (width > 600) return const EdgeInsets.all(24.0);
    return const EdgeInsets.all(20.0);
  }
}
