import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';

enum ScreenTestMode { solidColor, grid, checkerboard, gradient, colorBars }

class ScreenTestPage extends StatefulWidget {
  const ScreenTestPage({super.key});

  @override
  State<ScreenTestPage> createState() => _ScreenTestPageState();
}

class _ScreenTestPageState extends State<ScreenTestPage> {
  final List<Map<String, dynamic>> _solidColors = [
    {'name': 'Pure Red', 'color': const Color(0xFFFF0000)},
    {'name': 'Pure Green', 'color': const Color(0xFF00FF00)},
    {'name': 'Pure Blue', 'color': const Color(0xFF0000FF)},
    {'name': 'Pure White', 'color': const Color(0xFFFFFFFF)},
    {'name': 'Pure Black', 'color': const Color(0xFF000000)},
    {'name': 'Pure Yellow', 'color': const Color(0xFFFFFF00)},
    {'name': 'Pure Cyan', 'color': const Color(0xFF00FFFF)},
    {'name': 'Pure Magenta', 'color': const Color(0xFFFF00FF)},
    {'name': '50% Neutral Gray', 'color': const Color(0xFF808080)},
    {'name': '25% Dark Gray', 'color': const Color(0xFF404040)},
    {'name': '75% Light Gray', 'color': const Color(0xFFC0C0C0)},
  ];

  int _colorIndex = 0;
  ScreenTestMode _currentMode = ScreenTestMode.solidColor;
  bool _showControls = true;
  bool _isAutoPlaying = false;
  Timer? _hideTimer;
  Timer? _autoPlayTimer;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _startHideTimer();
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() => _showControls = false);
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
    if (_showControls) {
      _startHideTimer();
    }
  }

  void _nextTest() {
    setState(() {
      if (_currentMode == ScreenTestMode.solidColor) {
        if (_colorIndex < _solidColors.length - 1) {
          _colorIndex++;
        } else {
          _colorIndex = 0;
          _currentMode = ScreenTestMode.grid;
        }
      } else if (_currentMode == ScreenTestMode.grid) {
        _currentMode = ScreenTestMode.checkerboard;
      } else if (_currentMode == ScreenTestMode.checkerboard) {
        _currentMode = ScreenTestMode.gradient;
      } else if (_currentMode == ScreenTestMode.gradient) {
        _currentMode = ScreenTestMode.colorBars;
      } else {
        _currentMode = ScreenTestMode.solidColor;
        _colorIndex = 0;
      }
    });
    _startHideTimer();
  }

  void _prevTest() {
    setState(() {
      if (_currentMode == ScreenTestMode.solidColor) {
        if (_colorIndex > 0) {
          _colorIndex--;
        } else {
          _currentMode = ScreenTestMode.colorBars;
        }
      } else if (_currentMode == ScreenTestMode.colorBars) {
        _currentMode = ScreenTestMode.gradient;
      } else if (_currentMode == ScreenTestMode.gradient) {
        _currentMode = ScreenTestMode.checkerboard;
      } else if (_currentMode == ScreenTestMode.checkerboard) {
        _currentMode = ScreenTestMode.grid;
      } else if (_currentMode == ScreenTestMode.grid) {
        _currentMode = ScreenTestMode.solidColor;
        _colorIndex = _solidColors.length - 1;
      }
    });
    _startHideTimer();
  }

  void _toggleAutoPlay() {
    setState(() {
      _isAutoPlaying = !_isAutoPlaying;
    });
    _autoPlayTimer?.cancel();
    if (_isAutoPlaying) {
      _autoPlayTimer = Timer.periodic(const Duration(milliseconds: 1800), (_) {
        if (mounted) _nextTest();
      });
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _autoPlayTimer?.cancel();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  String _getModeTitle() {
    switch (_currentMode) {
      case ScreenTestMode.solidColor:
        return _solidColors[_colorIndex]['name'];
      case ScreenTestMode.grid:
        return 'Alignment Grid Pattern';
      case ScreenTestMode.checkerboard:
        return 'Contrast Checkerboard';
      case ScreenTestMode.gradient:
        return 'RGB Dynamic Gradients';
      case ScreenTestMode.colorBars:
        return 'SMPTE Color Bars';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggleControls,
        child: Stack(
          children: [
            // ── Test Canvas ──
            Positioned.fill(
              child: _buildTestCanvas(),
            ),

            // ── Top Bar with Title & Exit Button ──
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              top: _showControls ? 40 : -90,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.screenTestTitle,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _getModeTitle(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),

            // ── Bottom Floating Control Bar ──
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              bottom: _showControls ? 34 : -100,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.skip_previous_rounded, color: Colors.white, size: 26),
                      tooltip: 'Previous',
                      onPressed: _prevTest,
                    ),
                    IconButton(
                      icon: Icon(
                        _isAutoPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                        color: const Color(0xFF6366F1),
                        size: 38,
                      ),
                      tooltip: _isAutoPlaying ? 'Pause Auto-Cycle' : 'Start Auto-Cycle',
                      onPressed: _toggleAutoPlay,
                    ),
                    IconButton(
                      icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 26),
                      tooltip: 'Next',
                      onPressed: _nextTest,
                    ),
                    const SizedBox(
                      height: 24,
                      child: VerticalDivider(color: Colors.white30, width: 16),
                    ),
                    IconButton(
                      icon: Icon(
                        _currentMode == ScreenTestMode.solidColor ? Icons.palette_rounded : Icons.grid_view_rounded,
                        color: Colors.amberAccent,
                        size: 24,
                      ),
                      tooltip: 'Toggle Patterns',
                      onPressed: () {
                        setState(() {
                          _currentMode = _currentMode == ScreenTestMode.solidColor
                              ? ScreenTestMode.grid
                              : ScreenTestMode.solidColor;
                        });
                        _startHideTimer();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestCanvas() {
    switch (_currentMode) {
      case ScreenTestMode.solidColor:
        return Container(
          color: _solidColors[_colorIndex]['color'] as Color,
        );

      case ScreenTestMode.grid:
        return CustomPaint(
          painter: _GridPatternPainter(),
          size: Size.infinite,
        );

      case ScreenTestMode.checkerboard:
        return CustomPaint(
          painter: _CheckerboardPainter(),
          size: Size.infinite,
        );

      case ScreenTestMode.gradient:
        return Column(
          children: [
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black, Colors.red, Colors.white],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black, Colors.green, Colors.white],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black, Colors.blue, Colors.white],
                  ),
                ),
              ),
            ),
          ],
        );

      case ScreenTestMode.colorBars:
        return Row(
          children: const [
            Expanded(child: ColoredBox(color: Colors.white)),
            Expanded(child: ColoredBox(color: Colors.yellow)),
            Expanded(child: ColoredBox(color: Colors.cyan)),
            Expanded(child: ColoredBox(color: Colors.green)),
            Expanded(child: ColoredBox(color: Color(0xFFFF00FF))),
            Expanded(child: ColoredBox(color: Colors.red)),
            Expanded(child: ColoredBox(color: Colors.blue)),
            Expanded(child: ColoredBox(color: Colors.black)),
          ],
        );
    }
  }
}

class _GridPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = Colors.black;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.0;

    const step = 30.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CheckerboardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const sizeBox = 40.0;
    final whitePaint = Paint()..color = Colors.white;
    final blackPaint = Paint()..color = Colors.black;

    int cols = (size.width / sizeBox).ceil();
    int rows = (size.height / sizeBox).ceil();

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final isWhite = (r + c) % 2 == 0;
        final rect = Rect.fromLTWH(c * sizeBox, r * sizeBox, sizeBox, sizeBox);
        canvas.drawRect(rect, isWhite ? whitePaint : blackPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

