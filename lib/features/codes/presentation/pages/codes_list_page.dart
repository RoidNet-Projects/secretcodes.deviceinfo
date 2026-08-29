import 'package:flutter/material.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../data/models/secret_code_model.dart';
import '../../data/repositories/codes_repository.dart';
import '../widgets/code_card.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/banner_ad_widget.dart';
import '../../../../core/widgets/native_ad_widget.dart';
import '../../../../core/services/ad_service.dart';

class CodesListPage extends StatefulWidget {
  final String? initialOem;
  final String? initialCategory;

  const CodesListPage({
    super.key,
    this.initialOem,
    this.initialCategory,
  });

  @override
  State<CodesListPage> createState() => _CodesListPageState();
}

class _CodesListPageState extends State<CodesListPage> {
  final TextEditingController _searchController = TextEditingController();
  List<SecretCodeModel> _codes = [];
  bool _isLoading = true;

  String _selectedOem = 'ALL';
  String _selectedCategory = 'ALL';
  String _selectedRisk = 'ALL';
  bool _onlyFavorites = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialOem != null) {
      _selectedOem = widget.initialOem!;
    }
    if (widget.initialCategory != null) {
      _selectedCategory = widget.initialCategory!;
    }
    _loadCodes();
  }

  Future<void> _loadCodes() async {
    setState(() {
      _isLoading = true;
    });

    final results = await CodesRepository.instance.filterCodes(
      oemFilter: _selectedOem,
      categoryFilter: _selectedCategory,
      riskFilter: _selectedRisk,
      searchQuery: _searchController.text,
      onlyFavorites: _onlyFavorites,
    );

    if (mounted) {
      setState(() {
        _codes = results;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final oemList = [
      {'key': 'ALL', 'label': l10n.filterAll},
      {'key': 'UNIVERSAL', 'label': l10n.brandUniversal},
      {'key': 'SAMSUNG', 'label': l10n.brandSamsung},
      {'key': 'XIAOMI', 'label': l10n.brandXiaomi},
      {'key': 'HUAWEI', 'label': l10n.brandHuawei},
      {'key': 'OPPO', 'label': l10n.brandOppo},
      {'key': 'VIVO', 'label': l10n.brandVivo},
      {'key': 'REALME', 'label': l10n.brandRealme},
      {'key': 'BBK', 'label': l10n.brandBbk},
      {'key': 'APPLE', 'label': l10n.brandApple},
      {'key': 'SONY', 'label': l10n.brandSony},
      {'key': 'ASUS', 'label': l10n.brandAsus},
      {'key': 'GOOGLE', 'label': l10n.brandGoogle},
      {'key': 'MOTOROLA', 'label': l10n.brandMotorola},
      {'key': 'NOKIA', 'label': l10n.brandNokia},
    ];

    final categoryList = [
      {'key': 'ALL', 'label': l10n.filterAll},
      {'key': 'HARDWARE', 'label': l10n.catHardware},
      {'key': 'BATTERY', 'label': l10n.catBattery},
      {'key': 'NETWORK', 'label': l10n.catNetwork},
      {'key': 'CALLS', 'label': l10n.catCalls},
      {'key': 'SYSTEM', 'label': l10n.catSystem},
      {'key': 'PERFORMANCE', 'label': l10n.catPerformance},
      {'key': 'DESTRUCTIVE', 'label': l10n.catDestructive},
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.codes),
        actions: [
          IconButton(
            icon: Icon(
              _onlyFavorites ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
              color: _onlyFavorites ? AppColors.warning : null,
            ),
            tooltip: l10n.onlyFavorites,
            onPressed: () {
              setState(() {
                _onlyFavorites = !_onlyFavorites;
              });
              _loadCodes();
            },
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            // Search & Filter Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDarkAlt : AppColors.surfaceLight,
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Input Field
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F172A) : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? AppColors.borderDark : AppColors.borderLight,
                        width: 1.2,
                      ),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => _loadCodes(),
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: l10n.searchHint,
                        hintStyle: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.grey[400] : Colors.grey[500],
                        ),
                        prefixIcon: const Icon(Icons.search_rounded, size: 22, color: AppColors.primary),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 20),
                                onPressed: () {
                                  _searchController.clear();
                                  _loadCodes();
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Compact Modern Filter Selector Row
                  Row(
                    children: [
                      // OEM Filter Dropdown Pill
                      Expanded(
                        child: Container(
                          height: 42,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: _selectedOem != 'ALL'
                                ? AppColors.primary.withValues(alpha: isDark ? 0.25 : 0.12)
                                : (isDark ? AppColors.surfaceDark : Colors.white),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedOem != 'ALL'
                                  ? AppColors.primary
                                  : (isDark ? AppColors.borderDark : AppColors.borderLight),
                              width: 1.2,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedOem,
                              isExpanded: true,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                              items: oemList.map((item) {
                                return DropdownMenuItem<String>(
                                  value: item['key'],
                                  child: Text(
                                    item['label']!,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedOem = val);
                                  _loadCodes();
                                  AdService.incrementActionAndShowInterstitial(context, threshold: 2);
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Category Filter Dropdown Pill
                      Expanded(
                        child: Container(
                          height: 42,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: _selectedCategory != 'ALL'
                                ? AppColors.secondary.withValues(alpha: isDark ? 0.25 : 0.12)
                                : (isDark ? AppColors.surfaceDark : Colors.white),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedCategory != 'ALL'
                                  ? AppColors.secondary
                                  : (isDark ? AppColors.borderDark : AppColors.borderLight),
                              width: 1.2,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedCategory,
                              isExpanded: true,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                              items: categoryList.map((item) {
                                return DropdownMenuItem<String>(
                                  value: item['key'],
                                  child: Text(
                                    item['label']!,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedCategory = val);
                                  _loadCodes();
                                  AdService.incrementActionAndShowInterstitial(context, threshold: 2);
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Count Badge & Reset
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.showingCodesCount(_codes.length),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                  if (_selectedOem != 'ALL' || _selectedCategory != 'ALL' || _onlyFavorites)
                    TextButton.icon(
                      icon: const Icon(Icons.restart_alt_rounded, size: 16),
                      onPressed: () {
                        setState(() {
                          _selectedOem = 'ALL';
                          _selectedCategory = 'ALL';
                          _selectedRisk = 'ALL';
                          _onlyFavorites = false;
                          _searchController.clear();
                        });
                        _loadCodes();
                      },
                      label: Text(
                        l10n.filterAll,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
            ),

            // Codes List Content
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _codes.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.search_off_rounded, size: 64, color: Colors.grey),
                              const SizedBox(height: 12),
                              Text(
                                l10n.noCodesFound,
                                style: const TextStyle(fontSize: 14, color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          itemCount: _codes.length,
                          itemBuilder: (context, index) {
                            final codeWidget = CodeCard(
                              code: _codes[index],
                              onFavoriteChanged: _onlyFavorites ? _loadCodes : null,
                            );

                            if (index > 0 && index % 6 == 0) {
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  codeWidget,
                                  const NativeAdWidget.small(),
                                ],
                              );
                            }
                            return codeWidget;
                          },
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
