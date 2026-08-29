import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/banner_ad_widget.dart';

class PingTarget {
  final String nameEn;
  final String nameAr;
  final String host;
  final IconData icon;
  int? latencyMs;
  bool isTesting;
  bool hasError;

  PingTarget({
    required this.nameEn,
    required this.nameAr,
    required this.host,
    required this.icon,
    this.latencyMs,
    this.isTesting = false,
    this.hasError = false,
  });
}

class NetworkPingPage extends StatefulWidget {
  const NetworkPingPage({super.key});

  @override
  State<NetworkPingPage> createState() => _NetworkPingPageState();
}

class _NetworkPingPageState extends State<NetworkPingPage> {
  bool _isGlobalTesting = false;

  final List<PingTarget> _targets = [
    PingTarget(
      nameEn: 'Cloudflare DNS (1.1.1.1)',
      nameAr: 'خادم كلاود فلير (Cloudflare 1.1.1.1)',
      host: '1.1.1.1',
      icon: Icons.flash_on_rounded,
    ),
    PingTarget(
      nameEn: 'Google Public DNS (8.8.8.8)',
      nameAr: 'خادم جوجل العام (Google 8.8.8.8)',
      host: '8.8.8.8',
      icon: Icons.public_rounded,
    ),
    PingTarget(
      nameEn: 'OpenDNS Secure (208.67.222.222)',
      nameAr: 'خادم أوبن دي إن إس (OpenDNS)',
      host: '208.67.222.222',
      icon: Icons.security_rounded,
    ),
    PingTarget(
      nameEn: 'Global Web Gateway (HTTP Test)',
      nameAr: 'بوابة الويب العالمية (HTTP Gateway)',
      host: 'google.com',
      icon: Icons.language_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _runAllPings();
  }

  Future<void> _runAllPings() async {
    if (_isGlobalTesting) return;
    setState(() => _isGlobalTesting = true);

    for (var target in _targets) {
      await _pingSingleTarget(target);
    }

    if (mounted) {
      setState(() => _isGlobalTesting = false);
    }
  }

  Future<void> _pingSingleTarget(PingTarget target) async {
    setState(() {
      target.isTesting = true;
      target.hasError = false;
    });

    final stopwatch = Stopwatch()..start();
    try {
      final socket = await Socket.connect(
        target.host,
        target.host.contains('.') && !target.host.contains('.com') ? 53 : 80,
        timeout: const Duration(seconds: 3),
      );
      stopwatch.stop();
      socket.destroy();

      if (mounted) {
        setState(() {
          target.latencyMs = stopwatch.elapsedMilliseconds;
          target.isTesting = false;
        });
      }
    } catch (_) {
      stopwatch.stop();
      if (mounted) {
        setState(() {
          target.latencyMs = null;
          target.hasError = true;
          target.isTesting = false;
        });
      }
    }
  }

  Color _getLatencyColor(int? ms) {
    if (ms == null) return Colors.grey;
    if (ms < 50) return AppColors.success;
    if (ms < 100) return Colors.teal;
    if (ms < 180) return Colors.orange;
    return AppColors.error;
  }

  String _getLatencyRating(int? ms, bool isArabic) {
    if (ms == null) return isArabic ? 'غير متصل' : 'Offline';
    if (ms < 50) return isArabic ? 'ممتاز جداً للألعاب ⚡' : 'Ultra Fast (Gaming) ⚡';
    if (ms < 100) return isArabic ? 'جيد وسريع' : 'Good & Stable';
    if (ms < 180) return isArabic ? 'متوسط الاستجابة' : 'Moderate';
    return isArabic ? 'بطيء / تأخير مرتفع' : 'High Latency';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    // Calculate Average Ping
    final validPings = _targets.where((t) => t.latencyMs != null).map((t) => t.latencyMs!).toList();
    final avgPing = validPings.isNotEmpty ? (validPings.reduce((a, b) => a + b) / validPings.length).round() : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isArabic ? 'فاحص سرعة الاستجابة (Ping)' : 'Gaming & DNS Ping Test',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        actions: [
          IconButton(
            icon: _isGlobalTesting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                  )
                : const Icon(Icons.refresh_rounded),
            tooltip: isArabic ? 'إعادة الاختبار' : 'Refresh',
            onPressed: _isGlobalTesting ? null : _runAllPings,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                children: [
                  // Hero Latency Gauge Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                            : [const Color(0xFF0F172A), const Color(0xFF1E293B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isArabic ? 'متوسط سرعة الاستجابة' : 'Average Network Ping',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getLatencyColor(avgPing).withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: _getLatencyColor(avgPing), width: 1),
                              ),
                              child: Text(
                                _getLatencyRating(avgPing, isArabic),
                                style: TextStyle(
                                  color: _getLatencyColor(avgPing),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              avgPing != null ? '$avgPing' : '--',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 44,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'ms',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isArabic
                              ? 'زمن انتقال حزم البيانات (Latency) المناسب لألعاب أونلاين وبث الفيديو.'
                              : 'Real-time round-trip latency to edge network gateways.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 12,
                            height: 1.3,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Targets Header
                  Text(
                    isArabic ? 'مخدمات الفحص والـ DNS' : 'Ping Target Endpoints',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Endpoints List
                  ..._targets.map((target) {
                    final title = isArabic ? target.nameAr : target.nameEn;
                    final lat = target.latencyMs;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceDark : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? AppColors.borderDark : AppColors.borderLight,
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: isDark ? 0.2 : 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(target.icon, color: AppColors.primary, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  target.host,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'monospace',
                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (target.isTesting)
                            const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                            )
                          else if (target.hasError)
                            const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 22)
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: _getLatencyColor(lat).withValues(alpha: isDark ? 0.2 : 0.12),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: _getLatencyColor(lat).withValues(alpha: 0.5)),
                              ),
                              child: Text(
                                lat != null ? '$lat ms' : '--',
                                style: TextStyle(
                                  color: _getLatencyColor(lat),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 16),

                  // Run Button
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 3,
                    ),
                    icon: const Icon(Icons.speed_rounded, size: 22),
                    label: Text(
                      isArabic ? 'إعادة قياس سرعة الاتصال' : 'Test Latency Again',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    onPressed: _isGlobalTesting ? null : _runAllPings,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            // Bottom Banner Ad
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }
}
