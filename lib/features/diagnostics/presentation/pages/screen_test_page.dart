import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';

class ScreenTestPage extends StatefulWidget {
  const ScreenTestPage({super.key});

  @override
  State<ScreenTestPage> createState() => _ScreenTestPageState();
}

class _ScreenTestPageState extends State<ScreenTestPage> {
  final List<Color> _colors = [
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.white,
    Colors.black,
    Colors.yellow,
    Colors.cyan,
    const Color(0xFFFF00FF), // Magenta
    const Color(0xFF808080), // 50% Gray
  ];

  int _currentIndex = 0;
  bool _showHint = true;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showHint = false;
        });
      }
    });
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _nextColor() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % _colors.length;
      _showHint = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentColor = _colors[_currentIndex];
    final isLightColor = currentColor == Colors.white || currentColor == Colors.yellow;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: currentColor,
      body: GestureDetector(
        onTap: _nextColor,
        onLongPress: () => Navigator.pop(context),
        child: SizedBox.expand(
          child: Stack(
            children: [
              if (_showHint)
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      l10n.tapToCycleColors,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),

              // Small exit indicator in corner
              Positioned(
                top: 40,
                right: 20,
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: (isLightColor ? Colors.black : Colors.white).withValues(alpha: 0.2),
                  ),
                  icon: Icon(
                    Icons.close_rounded,
                    color: isLightColor ? Colors.black87 : Colors.white,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
