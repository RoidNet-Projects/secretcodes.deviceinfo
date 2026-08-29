import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_colors.dart';

class MultiTouchTestPage extends StatefulWidget {
  const MultiTouchTestPage({super.key});

  @override
  State<MultiTouchTestPage> createState() => _MultiTouchTestPageState();
}

class _TouchInfo {
  final int pointer;
  Offset position;
  final Color color;
  final double pressure;

  _TouchInfo({
    required this.pointer,
    required this.position,
    required this.color,
    required this.pressure,
  });
}

class _MultiTouchTestPageState extends State<MultiTouchTestPage> {
  final Map<int, _TouchInfo> _activePointers = {};
  int _maxTouchCount = 0;

  final List<Color> _palette = const [
    Color(0xFF3B82F6), // Blue
    Color(0xFF10B981), // Emerald
    Color(0xFFF59E0B), // Amber
    Color(0xFFEF4444), // Red
    Color(0xFF8B5CF6), // Purple
    Color(0xFFEC4899), // Pink
    Color(0xFF06B6D4), // Cyan
    Color(0xFF84CC16), // Lime
    Color(0xFFFF6900), // Orange
    Color(0xFF6366F1), // Indigo
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent event) {
    setState(() {
      final color = _palette[event.pointer % _palette.length];
      _activePointers[event.pointer] = _TouchInfo(
        pointer: event.pointer,
        position: event.localPosition,
        color: color,
        pressure: event.pressure > 0 ? event.pressure : 1.0,
      );
      _maxTouchCount = max(_maxTouchCount, _activePointers.length);
    });
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (_activePointers.containsKey(event.pointer)) {
      setState(() {
        _activePointers[event.pointer]!.position = event.localPosition;
      });
    }
  }

  void _onPointerUp(PointerUpEvent event) {
    setState(() {
      _activePointers.remove(event.pointer);
    });
  }

  void _onPointerCancel(PointerCancelEvent event) {
    setState(() {
      _activePointers.remove(event.pointer);
    });
  }

  void _resetMax() {
    setState(() {
      _maxTouchCount = _activePointers.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeCount = _activePointers.length;

    return Scaffold(
      backgroundColor: const Color(0xFF090D16),
      body: Listener(
        onPointerDown: _onPointerDown,
        onPointerMove: _onPointerMove,
        onPointerUp: _onPointerUp,
        onPointerCancel: _onPointerCancel,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          children: [
            // ── Grid & Multi-Touch Visual Canvas ──
            Positioned.fill(
              child: CustomPaint(
                painter: _MultiTouchPainter(
                  touches: _activePointers.values.toList(),
                ),
              ),
            ),

            // ── Top Header HUD ──
            Positioned(
              top: 40,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.testTouch,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.touchScreenPrompt,
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 11,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
                      tooltip: l10n.resetMaxCount,
                      onPressed: _resetMax,
                    ),
                  ],
                ),
              ),
            ),

            // ── Bottom Touch Stats HUD ──
            Positioned(
              bottom: 30,
              left: 20,
              right: 20,
              child: Row(
                children: [
                  // Active Touches Card
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            activeCount > 0 ? const Color(0xFF4338CA) : const Color(0xFF1E293B),
                            activeCount > 0 ? const Color(0xFF6366F1) : const Color(0xFF0F172A),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: activeCount > 0 ? AppColors.primaryLight : Colors.white12,
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '$activeCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            l10n.activeFingers,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Max Touches Detected Card
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF065F46), Color(0xFF047857)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF10B981),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '$_maxTouchCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            l10n.maxDetected,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MultiTouchPainter extends CustomPainter {
  final List<_TouchInfo> touches;
  _MultiTouchPainter({required this.touches});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw subtle background grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1.0;

    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // 2. Draw active touch rings and info
    for (int i = 0; i < touches.length; i++) {
      final touch = touches[i];
      final pos = touch.position;
      final color = touch.color;

      // Glow circle
      final glowPaint = Paint()
        ..color = color.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
      canvas.drawCircle(pos, 54, glowPaint);

      // Outer target ring
      final ringPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0;
      canvas.drawCircle(pos, 48, ringPaint);

      // Center solid core
      final corePaint = Paint()..color = color;
      canvas.drawCircle(pos, 16, corePaint);

      // Crosshair lines
      final crosshairPaint = Paint()
        ..color = color.withValues(alpha: 0.4)
        ..strokeWidth = 1.0;
      canvas.drawLine(Offset(pos.dx - 60, pos.dy), Offset(pos.dx + 60, pos.dy), crosshairPaint);
      canvas.drawLine(Offset(pos.dx, pos.dy - 60), Offset(pos.dx, pos.dy + 60), crosshairPaint);

      // Coordinate Text Label
      final textSpan = TextSpan(
        text: '#${touch.pointer + 1} (${pos.dx.toInt()}, ${pos.dy.toInt()})',
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          backgroundColor: Colors.black.withValues(alpha: 0.7),
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(pos.dx - textPainter.width / 2, pos.dy + 56));
    }
  }

  @override
  bool shouldRepaint(covariant _MultiTouchPainter oldDelegate) => true;
}
