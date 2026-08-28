import 'package:flutter/material.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_colors.dart';

class ProtocolGuideCard extends StatefulWidget {
  const ProtocolGuideCard({super.key});

  @override
  State<ProtocolGuideCard> createState() => _ProtocolGuideCardState();
}

class _ProtocolGuideCardState extends State<ProtocolGuideCard> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final protocols = [
      {
        'title': 'MMI Protocol',
        'sub': 'Man-Machine Interface',
        'badge': 'Local Modem',
        'badgeColor': const Color(0xFF3B82F6),
        'desc': l10n.protoMmiDesc,
        'example': '*#06# (Read IMEI / EID)',
      },
      {
        'title': 'USSD Protocol',
        'sub': 'Unstructured Supplementary Data',
        'badge': 'Network HLR',
        'badgeColor': const Color(0xFF10B981),
        'desc': l10n.protoUssdDesc,
        'example': '*#21# (Check Call Diverts)',
      },
      {
        'title': 'Android Broadcast',
        'sub': 'SECRET_CODE Intent',
        'badge': 'System Framework',
        'badgeColor': const Color(0xFF8B5CF6),
        'desc': l10n.protoBroadcastDesc,
        'example': '*#*#4636#*#* (Testing Menu)',
      },
      {
        'title': 'Calculator Mode',
        'sub': 'OEM Factory Mode',
        'badge': 'App Diagnostic',
        'badgeColor': const Color(0xFFF59E0B),
        'desc': l10n.protoCalcDesc,
        'example': '.12345+= (ASUS SMMI Test)',
      },
    ];

    final current = protocols[_selectedTabIndex];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.hub_rounded, color: AppColors.primary, size: 22),
              const SizedBox(width: 10),
              Text(
                l10n.protocolsGuideTitle,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Protocol Selector Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(protocols.length, (index) {
                final isSelected = _selectedTabIndex == index;
                final proto = protocols[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: ChoiceChip(
                    label: Text(
                      proto['title'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Colors.white : (isDark ? Colors.grey[300] : Colors.grey[800]),
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    backgroundColor: isDark ? AppColors.surfaceDarkAlt : AppColors.surfaceLightAlt,
                    onSelected: (val) {
                      if (val) setState(() => _selectedTabIndex = index);
                    },
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 12),

          // Details Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF030712) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      current['sub'] as String,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryLight),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: (current['badgeColor'] as Color).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        current['badge'] as String,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: current['badgeColor'] as Color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  current['desc'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.code_rounded, size: 14, color: AppColors.success),
                      const SizedBox(width: 6),
                      Text(
                        current['example'] as String,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
